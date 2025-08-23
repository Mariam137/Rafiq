import 'package:flutter/material.dart';
import '../services/community_service.dart';
import '../models/community_models.dart';

class CommentsDebugScreen extends StatefulWidget {
  const CommentsDebugScreen({super.key});

  @override
  State<CommentsDebugScreen> createState() => _CommentsDebugScreenState();
}

class _CommentsDebugScreenState extends State<CommentsDebugScreen> {
  final _communityService = CommunityService();
  final _postIdController = TextEditingController();
  final _commentController = TextEditingController();
  
  List<PostComment> _comments = [];
  List<CommunityPost> _posts = [];
  bool _isLoading = false;
  String _debugInfo = '';

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    setState(() => _isLoading = true);
    try {
      final posts = await _communityService.getPosts(limit: 5);
      setState(() {
        _posts = posts;
        _isLoading = false;
        _debugInfo = 'Loaded ${posts.length} posts';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _debugInfo = 'Error loading posts: $e';
      });
    }
  }

  Future<void> _loadComments(String postId) async {
    setState(() => _isLoading = true);
    try {
      final comments = await _communityService.getComments(postId);
      setState(() {
        _comments = comments;
        _isLoading = false;
        _debugInfo = 'Loaded ${comments.length} comments for post $postId';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _debugInfo = 'Error loading comments: $e';
      });
    }
  }

  Future<void> _addTestComment(String postId) async {
    if (_commentController.text.trim().isEmpty) return;
    
    setState(() => _isLoading = true);
    try {
      await _communityService.addComment(
        postId: postId,
        content: _commentController.text.trim(),
      );
      
      _commentController.clear();
      await _loadComments(postId);
      setState(() {
        _debugInfo = 'Comment added successfully';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _debugInfo = 'Error adding comment: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Comments Debug'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Debug info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Debug Info:',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(_debugInfo),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Posts list
            const Text(
              'Posts:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            
            Expanded(
              flex: 2,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: _posts.length,
                      itemBuilder: (context, index) {
                        final post = _posts[index];
                        return Card(
                          child: ListTile(
                            title: Text(post.title),
                            subtitle: Text('Comments: ${post.commentsCount}'),
                            trailing: ElevatedButton(
                              onPressed: () => _loadComments(post.id),
                              child: const Text('Load Comments'),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            
            const SizedBox(height: 16),
            
            // Add comment section
            if (_posts.isNotEmpty) ...[
              const Text(
                'Add Test Comment:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      decoration: const InputDecoration(
                        hintText: 'Enter test comment...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _posts.isNotEmpty 
                        ? () => _addTestComment(_posts.first.id)
                        : null,
                    child: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            
            // Comments list
            const Text(
              'Comments:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            
            Expanded(
              flex: 2,
              child: _comments.isEmpty
                  ? const Center(child: Text('No comments loaded'))
                  : ListView.builder(
                      itemCount: _comments.length,
                      itemBuilder: (context, index) {
                        final comment = _comments[index];
                        return Card(
                          child: ListTile(
                            title: Text(comment.username),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(comment.content),
                                Text('Created: ${comment.createdAt}'),
                                Text('Parent ID: ${comment.parentCommentId ?? "null"}'),
                                Text('Replies: ${comment.replies.length}'),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _postIdController.dispose();
    _commentController.dispose();
    super.dispose();
  }
}
