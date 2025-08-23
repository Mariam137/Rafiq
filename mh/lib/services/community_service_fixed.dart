import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../models/community_models.dart';

class CommunityService {
  static final CommunityService _instance = CommunityService._internal();
  factory CommunityService() => _instance;
  CommunityService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Collection references
  CollectionReference get _postsCollection => _firestore.collection('community_posts');
  CollectionReference get _commentsCollection => _firestore.collection('post_comments');
  CollectionReference get _usersCollection => _firestore.collection('community_users');

  String? get currentUserId => _auth.currentUser?.uid;
  
  // Helper method to ensure user exists in community collection
  Future<CommunityUser> _ensureUserExists() async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    CommunityUser? communityUser = await getCurrentUser();
    
    if (communityUser == null) {
      // Create the user if it doesn't exist
      communityUser = await createOrUpdateUser();
    }
    
    return communityUser;
  }
  
  // User Management
  Future<CommunityUser?> getCurrentUser() async {
    final userId = currentUserId;
    if (userId == null) return null;

    try {
      final doc = await _usersCollection.doc(userId).get();
      if (doc.exists) {
        return CommunityUser.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      print('Error getting current user: $e');
      return null;
    }
  }

  Future<CommunityUser> createOrUpdateUser({
    String? username,
    String? bio,
    List<String>? petTypes,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    // Check if user already exists
    final existingUser = await getCurrentUser();
    
    final userData = CommunityUser(
      id: user.uid,
      username: username ?? existingUser?.username ?? user.displayName ?? 'Pet Lover',
      email: user.email ?? '',
      photoUrl: user.photoURL,
      bio: bio ?? existingUser?.bio,
      petTypes: petTypes ?? existingUser?.petTypes ?? [],
      createdAt: existingUser?.createdAt ?? DateTime.now(),
      lastActive: DateTime.now(),
      postsCount: existingUser?.postsCount ?? 0,
      commentsCount: existingUser?.commentsCount ?? 0,
      following: existingUser?.following ?? [],
      followers: existingUser?.followers ?? [],
    );

    await _usersCollection.doc(user.uid).set(userData.toMap(), SetOptions(merge: true));
    return userData;
  }

  // Posts Management
  Future<List<CommunityPost>> getPosts({
    PostCategory? category,
    int limit = 20,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      Query query = _postsCollection.orderBy('createdAt', descending: true);

      if (category != null && category != PostCategory.all) {
        query = query.where('category', isEqualTo: category.value);
      }

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      query = query.limit(limit);

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => CommunityPost.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      print('Error getting posts: $e');
      return [];
    }
  }

  Future<CommunityPost?> getPost(String postId) async {
    try {
      final doc = await _postsCollection.doc(postId).get();
      if (doc.exists) {
        return CommunityPost.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      print('Error getting post: $e');
      return null;
    }
  }

  Future<CommunityPost> createPost({
    required String title,
    required String content,
    required PostCategory category,
    List<File>? images,
  }) async {
    try {
      print('Creating post...');
      
      // Ensure community user exists
      final communityUser = await _ensureUserExists();
      print('Community user ensured: ${communityUser.username}');

      // Upload images if provided
      List<String> imageUrls = [];
      if (images != null && images.isNotEmpty) {
        print('Uploading ${images.length} images...');
        imageUrls = await _uploadImages(images, 'posts');
        print('Images uploaded: $imageUrls');
      }

      final postData = CommunityPost(
        id: '',
        userId: communityUser.id,
        username: communityUser.username,
        userPhotoUrl: communityUser.photoUrl,
        category: category.value,
        title: title,
        content: content,
        imageUrls: imageUrls,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      print('Creating post document...');
      final docRef = await _postsCollection.add(postData.toMap());
      print('Post created with ID: ${docRef.id}');
      
      // Update user posts count
      await _usersCollection.doc(communityUser.id).update({
        'postsCount': FieldValue.increment(1),
        'lastActive': Timestamp.fromDate(DateTime.now()),
      });
      print('User stats updated');

      return postData.copyWith(id: docRef.id);
    } catch (e) {
      print('Error creating post: $e');
      rethrow;
    }
  }

  Future<void> updatePost({
    required String postId,
    String? title,
    String? content,
    PostCategory? category,
  }) async {
    final userId = currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    final updates = <String, dynamic>{
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    };

    if (title != null) updates['title'] = title;
    if (content != null) updates['content'] = content;
    if (category != null) updates['category'] = category.value;

    await _postsCollection.doc(postId).update(updates);
  }

  Future<void> deletePost(String postId) async {
    final userId = currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    final batch = _firestore.batch();

    // Delete the post
    batch.delete(_postsCollection.doc(postId));

    // Delete all comments for this post
    final comments = await _commentsCollection.where('postId', isEqualTo: postId).get();
    for (final comment in comments.docs) {
      batch.delete(comment.reference);
    }

    // Update user posts count
    batch.update(_usersCollection.doc(userId), {
      'postsCount': FieldValue.increment(-1),
    });

    await batch.commit();
  }

  // Likes Management
  Future<void> togglePostLike(String postId) async {
    final userId = currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    final postRef = _postsCollection.doc(postId);
    
    await _firestore.runTransaction((transaction) async {
      final postDoc = await transaction.get(postRef);
      if (!postDoc.exists) throw Exception('Post not found');

      final postData = postDoc.data() as Map<String, dynamic>;
      final likedBy = List<String>.from(postData['likedBy'] ?? []);

      if (likedBy.contains(userId)) {
        likedBy.remove(userId);
      } else {
        likedBy.add(userId);
      }

      transaction.update(postRef, {'likedBy': likedBy});
    });
  }

  Future<bool> isPostLikedByCurrentUser(String postId) async {
    final userId = currentUserId;
    if (userId == null) return false;

    try {
      final doc = await _postsCollection.doc(postId).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final likedBy = List<String>.from(data['likedBy'] ?? []);
        return likedBy.contains(userId);
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Comments Management
  Future<List<PostComment>> getComments(String postId) async {
    try {
      final snapshot = await _commentsCollection
          .where('postId', isEqualTo: postId)
          .where('parentCommentId', isNull: true)
          .orderBy('createdAt', descending: false)
          .get();

      List<PostComment> comments = [];
      
      for (final doc in snapshot.docs) {
        final comment = PostComment.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        
        // Get replies for this comment
        final repliesSnapshot = await _commentsCollection
            .where('parentCommentId', isEqualTo: doc.id)
            .orderBy('createdAt', descending: false)
            .get();

        final replies = repliesSnapshot.docs
            .map((replyDoc) => PostComment.fromMap(replyDoc.data() as Map<String, dynamic>, replyDoc.id))
            .toList();

        comments.add(comment.copyWith(replies: replies));
      }

      return comments;
    } catch (e) {
      print('Error getting comments: $e');
      return [];
    }
  }

  Future<PostComment> addComment({
    required String postId,
    required String content,
    String? parentCommentId,
    List<File>? images,
  }) async {
    try {
      print('Adding comment...');
      
      // Ensure community user exists
      final communityUser = await _ensureUserExists();
      print('Community user ensured for comment: ${communityUser.username}');

      // Upload images if provided
      List<String> imageUrls = [];
      if (images != null && images.isNotEmpty) {
        imageUrls = await _uploadImages(images, 'comments');
      }

      final commentData = PostComment(
        id: '',
        postId: postId,
        userId: communityUser.id,
        username: communityUser.username,
        userPhotoUrl: communityUser.photoUrl,
        content: content,
        imageUrls: imageUrls,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        parentCommentId: parentCommentId,
      );

      final docRef = await _commentsCollection.add(commentData.toMap());

      // Update post comments count and user comments count
      final batch = _firestore.batch();
      
      batch.update(_postsCollection.doc(postId), {
        'commentsCount': FieldValue.increment(1),
      });
      
      batch.update(_usersCollection.doc(communityUser.id), {
        'commentsCount': FieldValue.increment(1),
        'lastActive': Timestamp.fromDate(DateTime.now()),
      });

      await batch.commit();

      return commentData.copyWith(id: docRef.id);
    } catch (e) {
      print('Error adding comment: $e');
      rethrow;
    }
  }

  Future<void> toggleCommentLike(String commentId) async {
    final userId = currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    final commentRef = _commentsCollection.doc(commentId);
    
    await _firestore.runTransaction((transaction) async {
      final commentDoc = await transaction.get(commentRef);
      if (!commentDoc.exists) throw Exception('Comment not found');

      final commentData = commentDoc.data() as Map<String, dynamic>;
      final likedBy = List<String>.from(commentData['likedBy'] ?? []);

      if (likedBy.contains(userId)) {
        likedBy.remove(userId);
      } else {
        likedBy.add(userId);
      }

      transaction.update(commentRef, {'likedBy': likedBy});
    });
  }

  Future<void> deleteComment(String commentId) async {
    final userId = currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    final batch = _firestore.batch();

    // Get the comment to know which post to update
    final commentDoc = await _commentsCollection.doc(commentId).get();
    if (commentDoc.exists) {
      final commentData = commentDoc.data() as Map<String, dynamic>;
      final postId = commentData['postId'];

      // Delete the comment
      batch.delete(_commentsCollection.doc(commentId));

      // Delete all replies to this comment
      final replies = await _commentsCollection.where('parentCommentId', isEqualTo: commentId).get();
      for (final reply in replies.docs) {
        batch.delete(reply.reference);
      }

      // Update post comments count
      batch.update(_postsCollection.doc(postId), {
        'commentsCount': FieldValue.increment(-(1 + replies.docs.length)),
      });

      // Update user comments count
      batch.update(_usersCollection.doc(userId), {
        'commentsCount': FieldValue.increment(-(1 + replies.docs.length)),
      });

      await batch.commit();
    }
  }

  // Image Management
  Future<List<String>> _uploadImages(List<File> images, String folder) async {
    final userId = currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    List<String> imageUrls = [];

    for (int i = 0; i < images.length; i++) {
      final file = images[i];
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
      final ref = _storage.ref().child('$folder/$userId/$fileName');

      await ref.putFile(file);
      final downloadUrl = await ref.getDownloadURL();
      imageUrls.add(downloadUrl);
    }

    return imageUrls;
  }

  Future<List<File>> pickImages({int maxImages = 5}) async {
    final ImagePicker picker = ImagePicker();
    List<File> images = [];

    if (maxImages == 1) {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        images.add(File(image.path));
      }
    } else {
      final List<XFile> pickedImages = await picker.pickMultiImage();
      for (int i = 0; i < pickedImages.length && i < maxImages; i++) {
        images.add(File(pickedImages[i].path));
      }
    }

    return images;
  }

  Future<File?> pickImageFromCamera() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    
    if (image != null) {
      return File(image.path);
    }
    return null;
  }

  // Search and Filter
  Future<List<CommunityPost>> searchPosts(String query) async {
    try {
      // Note: Firestore doesn't support full-text search natively
      // For production, consider using Algolia or similar service
      final snapshot = await _postsCollection
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();

      return snapshot.docs
          .map((doc) => CommunityPost.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .where((post) =>
              post.title.toLowerCase().contains(query.toLowerCase()) ||
              post.content.toLowerCase().contains(query.toLowerCase()) ||
              post.username.toLowerCase().contains(query.toLowerCase()))
          .toList();
    } catch (e) {
      print('Error searching posts: $e');
      return [];
    }
  }

  Future<List<CommunityPost>> getUserPosts(String userId) async {
    try {
      final snapshot = await _postsCollection
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => CommunityPost.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      print('Error getting user posts: $e');
      return [];
    }
  }

  // Stream subscriptions for real-time updates
  Stream<List<CommunityPost>> getPostsStream({
    PostCategory? category,
    int limit = 20,
  }) {
    Query query = _postsCollection.orderBy('createdAt', descending: true);

    if (category != null && category != PostCategory.all) {
      query = query.where('category', isEqualTo: category.value);
    }

    query = query.limit(limit);

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => CommunityPost.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  Stream<List<PostComment>> getCommentsStream(String postId) {
    return _commentsCollection
        .where('postId', isEqualTo: postId)
        .where('parentCommentId', isNull: true)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => PostComment.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }
}

// Extension method to add copyWith to PostComment
extension PostCommentCopyWith on PostComment {
  PostComment copyWith({
    String? id,
    String? postId,
    String? userId,
    String? username,
    String? userPhotoUrl,
    String? content,
    List<String>? imageUrls,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? likedBy,
    String? parentCommentId,
    List<PostComment>? replies,
  }) {
    return PostComment(
      id: id ?? this.id,
      postId: postId ?? this.postId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      userPhotoUrl: userPhotoUrl ?? this.userPhotoUrl,
      content: content ?? this.content,
      imageUrls: imageUrls ?? this.imageUrls,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      likedBy: likedBy ?? this.likedBy,
      parentCommentId: parentCommentId ?? this.parentCommentId,
      replies: replies ?? this.replies,
    );
  }
}
