import 'package:flutter/material.dart';
import '../models/community_models.dart';
import '../services/community_service.dart';
import '../widgets/create_post_screen.dart';
import '../widgets/post_detail_screen.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _communityService = CommunityService();

  PostCategory _selectedCategory = PostCategory.all;
  List<CommunityPost> _posts = [];
  List<CommunityPost> _allPosts =
      []; // Keep track of all posts for category stats
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadPosts();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPosts() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      // Load all posts for category statistics
      final allPosts = await _communityService.getPosts(
        category: PostCategory.all,
        limit: 100, // Get more posts for better category statistics
      );

      // Load filtered posts for display
      final posts = await _communityService.getPosts(
        category: _selectedCategory,
        limit: 20,
      );

      setState(() {
        _allPosts = allPosts;
        _posts = posts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
      print('Error loading posts: $e');
    }
  }

  Future<void> _refreshPosts() async {
    await _loadPosts();
  }

  void _onCategoryChanged(PostCategory category) async {
    print('=== CATEGORY CHANGED ===');
    print('New category: ${category.displayName}');
    print('New category value: ${category.value}');
    print('Is it "all"? ${category == PostCategory.all}');

    setState(() {
      _selectedCategory = category;
      _isLoading = true;
    });

    try {
      // Load filtered posts for the selected category
      print('Calling getPosts with category: $category');
      final posts = await _communityService.getPosts(
        category: _selectedCategory,
        limit: 20,
      );

      setState(() {
        _posts = posts;
        _isLoading = false;
      });

      print('Category changed to: ${category.displayName} (${category.value})');
      print('Found ${posts.length} posts for this category');
      print('=== END CATEGORY CHANGED ===');
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
      print('Error loading posts for category ${category.displayName}: $e');
    }
  }

  Future<void> _navigateToCreatePost() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CreatePostScreen()),
    );

    if (result == true) {
      _refreshPosts();
    }
  }

  void _navigateToPostDetail(CommunityPost post) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PostDetailScreen(post: post)),
    );
  }

  Future<void> _togglePostLike(CommunityPost post) async {
    try {
      await _communityService.togglePostLike(post.id);
      // Refresh the specific post or reload all posts
      _refreshPosts();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to update like: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Pet Community',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implement search functionality
            },
          ),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshPosts),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Theme.of(context).colorScheme.primary,
          unselectedLabelColor: Colors.grey[600],
          indicatorColor: Theme.of(context).colorScheme.primary,
          tabs: const [
            Tab(text: 'Posts'),
            Tab(text: 'Categories'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildPostsTab(), _buildCategoriesTab()],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToCreatePost,
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildPostsTab() {
    return Column(
      children: [
        // Category filter
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: PostCategory.values.length,
            itemBuilder: (context, index) {
              final category = PostCategory.values[index];
              final isSelected = category == _selectedCategory;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(category.displayName),
                  selected: isSelected,
                  onSelected: (selected) => _onCategoryChanged(category),
                  backgroundColor: Colors.white,
                  selectedColor: Theme.of(
                    context,
                  ).colorScheme.primary.withOpacity(0.2),
                  labelStyle: TextStyle(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey[700],
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              );
            },
          ),
        ),

        // Posts list
        Expanded(child: _buildPostsList()),
      ],
    );
  }

  Widget _buildPostsList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Failed to load posts',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _refreshPosts,
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    if (_posts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.pets, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No posts yet',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'Be the first to share something!',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _navigateToCreatePost,
              icon: const Icon(Icons.add),
              label: const Text('Create Post'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshPosts,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _posts.length,
        itemBuilder: (context, index) {
          return _buildPostCard(_posts[index]);
        },
      ),
    );
  }

  Widget _buildCategoriesTab() {
    final categoryStats = [
      {
        'category': PostCategory.adoption,
        'icon': Icons.pets,
        'color': Colors.purple,
      },
      {
        'category': PostCategory.foodRecommendations,
        'icon': Icons.restaurant,
        'color': Colors.green,
      },
      {
        'category': PostCategory.lostAnimal,
        'icon': Icons.search,
        'color': Colors.red,
      },
      {
        'category': PostCategory.healthWellness,
        'icon': Icons.local_hospital,
        'color': Colors.blue,
      },
      {
        'category': PostCategory.trainingTips,
        'icon': Icons.school,
        'color': Colors.orange,
      },
      {
        'category': PostCategory.greenChoices,
        'icon': Icons.eco,
        'color': Colors.teal,
      },
      {
        'category': PostCategory.other,
        'icon': Icons.more_horiz,
        'color': Colors.grey,
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: categoryStats.length,
      itemBuilder: (context, index) {
        final item = categoryStats[index];
        final category = item['category'] as PostCategory;
        final postsInCategory = _allPosts
            .where(
              (post) =>
                  PostCategoryExtension.fromString(post.category) == category,
            )
            .length;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: (item['color'] as Color).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                item['icon'] as IconData,
                color: item['color'] as Color,
                size: 20,
              ),
            ),
            title: Text(
              category.displayName,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text('$postsInCategory posts'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _onCategoryChanged(category);
              _tabController.animateTo(0);
            },
          ),
        );
      },
    );
  }

  Widget _buildPostCard(CommunityPost post) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User info and category
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage: post.userPhotoUrl != null
                      ? NetworkImage(post.userPhotoUrl!)
                      : null,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primary.withOpacity(0.1),
                  child: post.userPhotoUrl == null
                      ? Text(
                          post.username.isNotEmpty
                              ? post.username[0].toUpperCase()
                              : 'U',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.username,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        _formatTime(post.createdAt),
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(post.category).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    PostCategoryExtension.fromString(post.category).displayName,
                    style: TextStyle(
                      color: _getCategoryColor(post.category),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Post content
            Text(
              post.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              post.content,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
                height: 1.4,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),

            // Images
            if (post.imageUrls.isNotEmpty) ...[
              const SizedBox(height: 12),
              PostImagesWidget(imageUrls: post.imageUrls, maxHeight: 200),
            ],

            const SizedBox(height: 12),

            // Actions
            Row(
              children: [
                InkWell(
                  onTap: () => _togglePostLike(post),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        FutureBuilder<bool>(
                          future: _communityService.isPostLikedByCurrentUser(
                            post.id,
                          ),
                          builder: (context, snapshot) {
                            final isLiked = snapshot.data ?? false;
                            return Icon(
                              isLiked ? Icons.favorite : Icons.favorite_border,
                              size: 18,
                              color: isLiked ? Colors.red : Colors.grey[600],
                            );
                          },
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${post.likesCount}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                InkWell(
                  onTap: () => _navigateToPostDetail(post),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.comment_outlined,
                          size: 18,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${post.commentsCount}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: () => _navigateToPostDetail(post),
                  child: Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'adoption':
        return Colors.purple;
      case 'food_recommendations':
        return Colors.green;
      case 'lost_animal':
        return Colors.red;
      case 'health_wellness':
        return Colors.blue;
      case 'training_tips':
        return Colors.orange;
      case 'green_choices':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
