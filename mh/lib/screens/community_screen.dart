import 'package:flutter/material.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Adoption',
    'Food Recommendations',
    'Lost Animal',
    'Health & Wellness',
    'Training Tips',
    'Other',
  ];

  final List<CommunityPost> _posts = [
    CommunityPost(
      id: '1',
      username: 'PetLover2024',
      avatar: 'PL',
      category: 'Adoption',
      title: 'Looking for a loving home for rescued puppies',
      content:
          'I have 4 beautiful golden retriever mix puppies that need loving homes. They are 8 weeks old, vaccinated, and very friendly with children.',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      likes: 24,
      comments: 8,
      isLiked: false,
    ),
    CommunityPost(
      id: '2',
      username: 'HealthyPets',
      avatar: 'HP',
      category: 'Food Recommendations',
      title: 'Best grain-free food for sensitive stomachs?',
      content:
          'My German Shepherd has been having digestive issues. Can anyone recommend a good grain-free food that\'s gentle on the stomach?',
      timestamp: DateTime.now().subtract(const Duration(hours: 4)),
      likes: 15,
      comments: 12,
      isLiked: true,
    ),
    CommunityPost(
      id: '3',
      username: 'CatMom',
      avatar: 'CM',
      category: 'Health & Wellness',
      title: 'Indoor cat exercise ideas?',
      content:
          'My cat is getting a bit overweight and I need some creative exercise ideas for indoor cats. Any suggestions?',
      timestamp: DateTime.now().subtract(const Duration(hours: 6)),
      likes: 31,
      comments: 18,
      isLiked: false,
    ),
    CommunityPost(
      id: '4',
      username: 'DogTrainer',
      avatar: 'DT',
      category: 'Training Tips',
      title: 'Positive reinforcement success story',
      content:
          'After 3 months of consistent positive reinforcement training, my rescue dog has completely stopped destructive behavior. Patience really pays off!',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      likes: 67,
      comments: 23,
      isLiked: true,
    ),
    CommunityPost(
      id: '5',
      username: 'LostPetAlert',
      avatar: 'LP',
      category: 'Lost Animal',
      title: 'FOUND: Small white dog near Central Park',
      content:
          'Found a small white Maltese near Central Park entrance. Very friendly, appears to be well-cared for. Contact me if this is your pet!',
      timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
      likes: 89,
      comments: 15,
      isLiked: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<CommunityPost> get _filteredPosts {
    if (_selectedCategory == 'All') {
      return _posts;
    }
    return _posts.where((post) => post.category == _selectedCategory).toList();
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
              // Implement search functionality
            },
          ),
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
        onPressed: () {
          _showCreatePostDialog();
        },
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
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final category = _categories[index];
              final isSelected = category == _selectedCategory;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedCategory = category;
                    });
                  },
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
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _filteredPosts.length,
            itemBuilder: (context, index) {
              return _buildPostCard(_filteredPosts[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoriesTab() {
    final categoryStats = [
      {
        'name': 'Adoption',
        'posts': 45,
        'icon': Icons.pets,
        'color': Colors.purple,
      },
      {
        'name': 'Food Recommendations',
        'posts': 89,
        'icon': Icons.restaurant,
        'color': Colors.green,
      },
      {
        'name': 'Lost Animal',
        'posts': 23,
        'icon': Icons.search,
        'color': Colors.red,
      },
      {
        'name': 'Health & Wellness',
        'posts': 67,
        'icon': Icons.local_hospital,
        'color': Colors.blue,
      },
      {
        'name': 'Training Tips',
        'posts': 134,
        'icon': Icons.school,
        'color': Colors.orange,
      },
      {
        'name': 'Other',
        'posts': 78,
        'icon': Icons.more_horiz,
        'color': Colors.grey,
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: categoryStats.length,
      itemBuilder: (context, index) {
        final category = categoryStats[index];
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
                color: (category['color'] as Color).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                category['icon'] as IconData,
                color: category['color'] as Color,
                size: 20,
              ),
            ),
            title: Text(
              category['name'] as String,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text('${category['posts']} posts'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              setState(() {
                _selectedCategory = category['name'] as String;
                _tabController.animateTo(0);
              });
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
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primary.withOpacity(0.1),
                  child: Text(
                    post.avatar,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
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
                        _formatTime(post.timestamp),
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
                    post.category,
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
            ),
            const SizedBox(height: 12),

            // Actions
            Row(
              children: [
                InkWell(
                  onTap: () {
                    setState(() {
                      post.isLiked = !post.isLiked;
                      if (post.isLiked) {
                        post.likes++;
                      } else {
                        post.likes--;
                      }
                    });
                  },
                  child: Row(
                    children: [
                      Icon(
                        post.isLiked ? Icons.favorite : Icons.favorite_border,
                        size: 18,
                        color: post.isLiked ? Colors.red : Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${post.likes}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Row(
                  children: [
                    Icon(
                      Icons.comment_outlined,
                      size: 18,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${post.comments}',
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  ],
                ),
                const Spacer(),
                Icon(Icons.share_outlined, size: 18, color: Colors.grey[600]),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Adoption':
        return Colors.purple;
      case 'Food Recommendations':
        return Colors.green;
      case 'Lost Animal':
        return Colors.red;
      case 'Health & Wellness':
        return Colors.blue;
      case 'Training Tips':
        return Colors.orange;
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

  void _showCreatePostDialog() {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    String selectedCategory = 'Other';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Create New Post'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: _categories.skip(1).map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedCategory = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: contentController,
                  decoration: const InputDecoration(
                    labelText: 'Content',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 4,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.trim().isNotEmpty &&
                    contentController.text.trim().isNotEmpty) {
                  // Add the new post
                  setState(() {
                    _posts.insert(
                      0,
                      CommunityPost(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        username: 'You',
                        avatar: 'You',
                        category: selectedCategory,
                        title: titleController.text.trim(),
                        content: contentController.text.trim(),
                        timestamp: DateTime.now(),
                        likes: 0,
                        comments: 0,
                        isLiked: false,
                      ),
                    );
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Post'),
            ),
          ],
        ),
      ),
    );
  }
}

class CommunityPost {
  final String id;
  final String username;
  final String avatar;
  final String category;
  final String title;
  final String content;
  final DateTime timestamp;
  int likes;
  final int comments;
  bool isLiked;

  CommunityPost({
    required this.id,
    required this.username,
    required this.avatar,
    required this.category,
    required this.title,
    required this.content,
    required this.timestamp,
    required this.likes,
    required this.comments,
    required this.isLiked,
  });
}
