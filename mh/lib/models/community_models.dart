import 'package:cloud_firestore/cloud_firestore.dart';

class CommunityPost {
  final String id;
  final String userId;
  final String username;
  final String? userPhotoUrl;
  final String category;
  final String title;
  final String content;
  final List<String> imageUrls;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> likedBy;
  final int commentsCount;
  final Map<String, dynamic> metadata;

  CommunityPost({
    required this.id,
    required this.userId,
    required this.username,
    this.userPhotoUrl,
    required this.category,
    required this.title,
    required this.content,
    this.imageUrls = const [],
    required this.createdAt,
    required this.updatedAt,
    this.likedBy = const [],
    this.commentsCount = 0,
    this.metadata = const {},
  });

  bool get isLikedByCurrentUser {
    // This will be set by the service based on current user
    return false;
  }

  int get likesCount => likedBy.length;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'username': username,
      'userPhotoUrl': userPhotoUrl,
      'category': category,
      'title': title,
      'content': content,
      'imageUrls': imageUrls,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'likedBy': likedBy,
      'commentsCount': commentsCount,
      'metadata': metadata,
    };
  }

  factory CommunityPost.fromMap(Map<String, dynamic> map, String documentId) {
    return CommunityPost(
      id: documentId,
      userId: map['userId'] ?? '',
      username: map['username'] ?? '',
      userPhotoUrl: map['userPhotoUrl'],
      category: map['category'] ?? '',
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      likedBy: List<String>.from(map['likedBy'] ?? []),
      commentsCount: map['commentsCount'] ?? 0,
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
    );
  }

  CommunityPost copyWith({
    String? id,
    String? userId,
    String? username,
    String? userPhotoUrl,
    String? category,
    String? title,
    String? content,
    List<String>? imageUrls,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? likedBy,
    int? commentsCount,
    Map<String, dynamic>? metadata,
  }) {
    return CommunityPost(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      userPhotoUrl: userPhotoUrl ?? this.userPhotoUrl,
      category: category ?? this.category,
      title: title ?? this.title,
      content: content ?? this.content,
      imageUrls: imageUrls ?? this.imageUrls,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      likedBy: likedBy ?? this.likedBy,
      commentsCount: commentsCount ?? this.commentsCount,
      metadata: metadata ?? this.metadata,
    );
  }
}

class PostComment {
  final String id;
  final String postId;
  final String userId;
  final String username;
  final String? userPhotoUrl;
  final String content;
  final List<String> imageUrls;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> likedBy;
  final String? parentCommentId;
  final List<PostComment> replies;

  PostComment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.username,
    this.userPhotoUrl,
    required this.content,
    this.imageUrls = const [],
    required this.createdAt,
    required this.updatedAt,
    this.likedBy = const [],
    this.parentCommentId,
    this.replies = const [],
  });

  bool get isReply => parentCommentId != null;
  int get likesCount => likedBy.length;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'postId': postId,
      'userId': userId,
      'username': username,
      'userPhotoUrl': userPhotoUrl,
      'content': content,
      'imageUrls': imageUrls,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'likedBy': likedBy,
      'parentCommentId': parentCommentId,
    };
  }

  factory PostComment.fromMap(Map<String, dynamic> map, String documentId) {
    return PostComment(
      id: documentId,
      postId: map['postId'] ?? '',
      userId: map['userId'] ?? '',
      username: map['username'] ?? '',
      userPhotoUrl: map['userPhotoUrl'],
      content: map['content'] ?? '',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      likedBy: List<String>.from(map['likedBy'] ?? []),
      parentCommentId: map['parentCommentId'],
    );
  }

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

class CommunityUser {
  final String id;
  final String username;
  final String email;
  final String? photoUrl;
  final String? bio;
  final List<String> petTypes;
  final DateTime createdAt;
  final DateTime lastActive;
  final int postsCount;
  final int commentsCount;
  final List<String> following;
  final List<String> followers;

  CommunityUser({
    required this.id,
    required this.username,
    required this.email,
    this.photoUrl,
    this.bio,
    this.petTypes = const [],
    required this.createdAt,
    required this.lastActive,
    this.postsCount = 0,
    this.commentsCount = 0,
    this.following = const [],
    this.followers = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'photoUrl': photoUrl,
      'bio': bio,
      'petTypes': petTypes,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastActive': Timestamp.fromDate(lastActive),
      'postsCount': postsCount,
      'commentsCount': commentsCount,
      'following': following,
      'followers': followers,
    };
  }

  factory CommunityUser.fromMap(Map<String, dynamic> map, String documentId) {
    return CommunityUser(
      id: documentId,
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      photoUrl: map['photoUrl'],
      bio: map['bio'],
      petTypes: List<String>.from(map['petTypes'] ?? []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastActive: (map['lastActive'] as Timestamp?)?.toDate() ?? DateTime.now(),
      postsCount: map['postsCount'] ?? 0,
      commentsCount: map['commentsCount'] ?? 0,
      following: List<String>.from(map['following'] ?? []),
      followers: List<String>.from(map['followers'] ?? []),
    );
  }

  CommunityUser copyWith({
    String? id,
    String? username,
    String? email,
    String? photoUrl,
    String? bio,
    List<String>? petTypes,
    DateTime? createdAt,
    DateTime? lastActive,
    int? postsCount,
    int? commentsCount,
    List<String>? following,
    List<String>? followers,
  }) {
    return CommunityUser(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      bio: bio ?? this.bio,
      petTypes: petTypes ?? this.petTypes,
      createdAt: createdAt ?? this.createdAt,
      lastActive: lastActive ?? this.lastActive,
      postsCount: postsCount ?? this.postsCount,
      commentsCount: commentsCount ?? this.commentsCount,
      following: following ?? this.following,
      followers: followers ?? this.followers,
    );
  }
}

enum PostCategory {
  all,
  adoption,
  foodRecommendations,
  lostAnimal,
  healthWellness,
  trainingTips,
  greenChoices,
  other,
}

extension PostCategoryExtension on PostCategory {
  String get displayName {
    switch (this) {
      case PostCategory.all:
        return 'All';
      case PostCategory.adoption:
        return 'Adoption';
      case PostCategory.foodRecommendations:
        return 'Food Recommendations';
      case PostCategory.lostAnimal:
        return 'Lost Animal';
      case PostCategory.healthWellness:
        return 'Health & Wellness';
      case PostCategory.trainingTips:
        return 'Training Tips';
      case PostCategory.greenChoices:
        return 'Green Choices';
      case PostCategory.other:
        return 'Other';
    }
  }

  String get value {
    switch (this) {
      case PostCategory.all:
        return 'all';
      case PostCategory.adoption:
        return 'adoption';
      case PostCategory.foodRecommendations:
        return 'food_recommendations';
      case PostCategory.lostAnimal:
        return 'lost_animal';
      case PostCategory.healthWellness:
        return 'health_wellness';
      case PostCategory.trainingTips:
        return 'training_tips';
      case PostCategory.greenChoices:
        return 'green_choices';
      case PostCategory.other:
        return 'other';
    }
  }

  static PostCategory fromString(String value) {
    switch (value) {
      case 'adoption':
        return PostCategory.adoption;
      case 'food_recommendations':
        return PostCategory.foodRecommendations;
      case 'lost_animal':
        return PostCategory.lostAnimal;
      case 'health_wellness':
        return PostCategory.healthWellness;
      case 'training_tips':
        return PostCategory.trainingTips;
      case 'green_choices':
        return PostCategory.greenChoices;
      case 'other':
        return PostCategory.other;
      default:
        return PostCategory.other;
    }
  }
}
