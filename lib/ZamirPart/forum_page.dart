import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// ==========================================
// 1. DATA MODELS
// ==========================================

class ForumComment {
  String id;
  String author;
  String text;
  DateTime timestamp;

  ForumComment({
    required this.id,
    required this.author,
    required this.text,
    required this.timestamp,
  });
}

class ForumPost {
  String id;
  String author;
  String content;
  DateTime timestamp;
  int likeCount;
  bool isLiked;
  List<ForumComment> comments;
  String? tag;
  bool isPoll;
  List<String>? pollOptions;
  bool isVerified;

  ForumPost({
    required this.id,
    required this.author,
    required this.content,
    required this.timestamp,
    this.likeCount = 0,
    this.isLiked = false,
    required this.comments,
    this.tag,
    this.isPoll = false,
    this.pollOptions,
    this.isVerified = false,
  });
}

// ==========================================
// 2. MAIN APP WRAPPER (To make it runnable)
// ==========================================

void main() {
  runApp(const LearnifyApp());
}

class LearnifyApp extends StatelessWidget {
  const LearnifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Learnify Forum',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2196F3)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F9FE),
      ),
      home: const ForumPage(),
    );
  }
}

// ==========================================
// 3. FORUM PAGE (Redesigned matching PNG)
// ==========================================

class ForumPage extends StatefulWidget {
  const ForumPage({super.key});

  @override
  State<ForumPage> createState() => _ForumPageState();
}

class _ForumPageState extends State<ForumPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = "All";
  String _searchQuery = "";

  final List<String> _categories = ["All", "Academic", "General", "Events"];
  final List<Map<String, dynamic>> _trendingTopics = [
    {"icon": Icons.trending_up, "title": "SPM Math Tips"},
    {"icon": Icons.trending_up, "title": "Scholarship 2025"},
    {"icon": Icons.trending_up, "title": "Biology Exam"},
  ];

  // Dummy current user
  final String currentUserName = "Ali bin Ahmad";

  // Dummy data matching the PNG image provided
  final List<ForumPost> _allPosts = [
    ForumPost(
      id: "1",
      author: "Siti Sarah",
      content: "Siapa tahu cara nak selesaikan Quadratic Equation guna formula? Discriminant part still confuses me. Any tips?",
      timestamp: DateTime.now().subtract(const Duration(minutes: 67)), // roughly 1:07 AM
      likeCount: 15,
      tag: "HELP WANTED",
      isVerified: true,
      comments: [
        ForumComment(id: "c1", author: "Dr. Zulkifli", text: "Guna rumus -b ± sqrt(b^2 - 4ac) / 2a", timestamp: DateTime.now()),
      ],
    ),
    ForumPost(
      id: "2",
      author: "Mujahid",
      content: "Quick Poll: Which subject is giving you the most trouble this semester?",
      timestamp: DateTime.now().subtract(const Duration(hours: 2, minutes: 23)), // roughly 2:37 AM
      likeCount: 8,
      tag: "POLL",
      isPoll: true,
      pollOptions: ["Add Math", "Chemistry", "Physics"],
      comments: [],
    ),
  ];

  List<ForumPost> get _filteredPosts {
    List<ForumPost> posts = _allPosts;
    if (_selectedCategory != "All") {
      // Simulation: Academic matches posts with specific tags
      if (_selectedCategory == "Academic") {
        posts = posts.where((p) => p.tag == "HELP WANTED" || p.tag == "POLL").toList();
      }
    }
    if (_searchQuery.isNotEmpty) {
      posts = posts.where((p) => 
        p.content.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        p.author.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }
    return posts;
  }

  void _toggleLike(ForumPost post) {
    setState(() {
      if (post.isLiked) {
        post.likeCount--;
        post.isLiked = false;
      } else {
        post.likeCount++;
        post.isLiked = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF2196F3);

    return Scaffold(
      body: Column(
        children: [
          // 1. Blue Header Section
          Container(
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 25),
            decoration: const BoxDecoration(
              color: primaryBlue,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(35),
                bottomRight: Radius.circular(35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.maybePop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                      ),
                    ),
                    const Text(
                      "COMMUNITY FORUM",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(width: 40), 
                  ],
                ),
                const SizedBox(height: 30),
                const Text(
                  "Connect & Share",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 32),
                ),
                const Text(
                  "4 ACTIVE TOPICS TODAY",
                  style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                ),
                const SizedBox(height: 25),
                // Search Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: const InputDecoration(
                      hintText: "Search topics or students...",
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                      prefixIcon: Icon(Icons.search, color: primaryBlue),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 20),
              children: [
                // 2. Trending Topics horizontal list
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    "TRENDING TOPICS",
                    style: TextStyle(color: Colors.blue.shade900, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1.2),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    itemCount: _trendingTopics.length,
                    itemBuilder: (context, index) {
                      final topic = _trendingTopics[index];
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue.shade50),
                        ),
                        child: Row(
                          children: [
                            Icon(topic['icon'], size: 16, color: primaryBlue),
                            const SizedBox(width: 8),
                            Text(topic['title'], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 25),

                // 3. Category Filter Capsuls
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
                      bool isSelected = _selectedCategory == cat;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 5),
                          padding: const EdgeInsets.symmetric(horizontal: 25),
                          decoration: BoxDecoration(
                            color: isSelected ? primaryBlue : Colors.blue.shade50.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            cat,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.blue.shade700,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // 4. Forum Posts Feed
                ..._filteredPosts.map((post) => _buildPostCard(post)),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: primaryBlue,
        label: const Text("Start Topic", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.add_circle_outline, color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  Widget _buildPostCard(ForumPost post) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.blue.shade50,
                    child: Text(post.author[0], style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E88E5))),
                  ),
                  if (post.isVerified)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: const Icon(Icons.stars_rounded, color: Colors.amber, size: 14),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post.author, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                    Text(DateFormat('h:mm a').format(post.timestamp), style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              if (post.tag != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: post.tag == "POLL" ? Colors.blue.shade50 : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    post.tag!,
                    style: TextStyle(
                      color: post.tag == "POLL" ? Colors.blue : Colors.redAccent,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            post.content,
            style: const TextStyle(fontSize: 14, height: 1.5, color: Colors.black87, fontWeight: FontWeight.w500),
          ),
          
          if (post.isPoll && post.pollOptions != null) ...[
            const SizedBox(height: 20),
            ...post.pollOptions!.map((opt) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.blue.shade50.withOpacity(0.3),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.blue.shade50),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(opt, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)),
                  const Icon(Icons.circle_outlined, size: 20, color: Colors.blue),
                ],
              ),
            )),
          ],

          const SizedBox(height: 20),
          Row(
            children: [
              // Like action
              _buildActionButton(
                icon: post.isLiked ? Icons.favorite : Icons.favorite_border_rounded,
                color: post.isLiked ? Colors.red : Colors.redAccent,
                label: post.likeCount.toString(),
                onTap: () => _toggleLike(post),
              ),
              const SizedBox(width: 15),
              // Comment action
              _buildActionButton(
                icon: Icons.chat_bubble_outline_rounded,
                color: Colors.black54,
                label: post.comments.length.toString(),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ForumCommentsPage(post: post, currentUserName: currentUserName)),
                  ).then((_) => setState(() {}));
                },
              ),
              const Spacer(),
              Icon(Icons.bookmark_border_rounded, color: Colors.grey.shade400, size: 22),
              const SizedBox(width: 15),
              Icon(Icons.share_outlined, color: Colors.grey.shade400, size: 22),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({required IconData icon, required Color color, required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 4. COMMENTS PAGE
// ==========================================

class ForumCommentsPage extends StatefulWidget {
  final ForumPost post;
  final String currentUserName;

  const ForumCommentsPage({super.key, required this.post, required this.currentUserName});

  @override
  State<ForumCommentsPage> createState() => _ForumCommentsPageState();
}

class _ForumCommentsPageState extends State<ForumCommentsPage> {
  final TextEditingController _commentController = TextEditingController();

  void _addComment() {
    if (_commentController.text.trim().isEmpty) return;
    setState(() {
      widget.post.comments.add(
        ForumComment(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          author: widget.currentUserName,
          text: _commentController.text.trim(),
          timestamp: DateTime.now(),
        ),
      );
      _commentController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF2196F3);
    return Scaffold(
      appBar: AppBar(
        title: const Text("Comments", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Original Post Summary
          Container(
            padding: const EdgeInsets.all(20),
            width: double.infinity,
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.blue.shade50,
                      child: Text(widget.post.author[0], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: primaryBlue)),
                    ),
                    const SizedBox(width: 10),
                    Text(widget.post.author, style: const TextStyle(fontWeight: FontWeight.w900, color: primaryBlue, fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(widget.post.content, style: const TextStyle(fontSize: 15, color: Colors.black87, height: 1.5)),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 0.5),

          // Comments List
          Expanded(
            child: widget.post.comments.isEmpty
                ? const Center(child: Text("No comments yet.", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)))
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: widget.post.comments.length,
                    itemBuilder: (context, index) {
                      final comment = widget.post.comments[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 18),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.blue.shade50),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 10, offset: const Offset(0, 4))
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(comment.author, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.black87)),
                            const SizedBox(height: 8),
                            Text(comment.text, style: const TextStyle(fontSize: 14, color: Colors.black54, height: 1.4)),
                          ],
                        ),
                      );
                    },
                  ),
          ),

          // Input Field
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, -5))],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 25),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: TextField(
                        controller: _commentController,
                        decoration: const InputDecoration(
                          hintText: "Add a comment...",
                          border: InputBorder.none,
                          hintStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: _addComment,
                    child: const CircleAvatar(
                      radius: 25,
                      backgroundColor: primaryBlue,
                      child: Icon(Icons.send_rounded, color: Colors.white, size: 22),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
