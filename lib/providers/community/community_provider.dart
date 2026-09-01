import 'package:flutter/material.dart';

class CommunityProvider extends ChangeNotifier {
  String _selectedFilter = 'All'; // Filters: All, Facebook, Instagram, Videos

  String get selectedFilter => _selectedFilter;

  final List<String> filters = const ['All', 'Facebook', 'Instagram', 'Videos'];

  // 🟢 Crash-proof mock posts data
  final List<Map<String, dynamic>> _allPosts = [
    {
      'id': '1',
      'authorName': 'BloodConnect Official',
      'authorImage': '', // Safe fallback
      'timeAgo': '2 hours ago',
      'content':
          'Every drop counts! 🩸\nTogether we can save more lives.\n#DonateBlood #SaveLives',
      'postImage': null, // Programmatic Banner Card render hoga
      'bannerTitle': 'DONATE BLOOD\nSAVE LIVES',
      'likes': 125,
      'shares': 12,
      'isLiked': true,
      'platform': 'Facebook',
    },
    {
      'id': '2',
      'authorName': 'BloodConnect Official',
      'authorImage': '',
      'timeAgo': '1 day ago',
      'content':
          'Blood donation camp was a huge success in Lahore General Hospital!\nThank you everyone for participating ❤️',
      'postImage': null,
      'bannerTitle': null, // Text-only post
      'likes': 342,
      'shares': 45,
      'isLiked': false,
      'platform': 'Instagram',
    },
    {
      'id': '3',
      'authorName': 'BloodConnect Official',
      'authorImage': '',
      'timeAgo': '3 days ago',
      'content':
          'Learn how your single blood donation helps emergency room patients in critical condition.',
      'postImage': null,
      'bannerTitle': 'BE A DONOR\nBE SOMEONE\'S HOPE',
      'likes': 89,
      'shares': 8,
      'isLiked': false,
      'platform': 'Videos',
    },
  ];

  // 🔹 Filtered Posts
  List<Map<String, dynamic>> get posts {
    if (_selectedFilter == 'All') return _allPosts;
    return _allPosts
        .where((post) => post['platform'] == _selectedFilter)
        .toList();
  }

  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  void toggleLike(String postId) {
    final index = _allPosts.indexWhere((p) => p['id'] == postId);
    if (index != -1) {
      final isLiked = _allPosts[index]['isLiked'];
      _allPosts[index]['isLiked'] = !isLiked;
      _allPosts[index]['likes'] += isLiked ? -1 : 1;
      notifyListeners();
    }
  }

  void sharePost(String postId) {
    debugPrint('Sharing post $postId');
  }
}
