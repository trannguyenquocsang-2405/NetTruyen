import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:study_app/models/usermodel.dart';
import 'package:study_app/models/bookmodel.dart';
import 'package:study_app/services/adminservices/bookservice.dart';
import 'package:study_app/darkmode.dart';
import 'package:study_app/listhome/attendance_page.dart';
import 'package:study_app/vip/vippage.dart';
import 'package:study_app/search/bookdetail.dart';
import 'package:study_app/listhome/buybook_page.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  UserModel? user;
  bool isLoading = true;
  late Stream<List<Book>> _booksStream = BookService().getBooks();

  final PageController _pageController = PageController(viewportFraction: 0.9);
  int _currentBannerIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    fetchUserData();
    _startBannerTimer();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startBannerTimer() {
    _timer = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (_pageController.hasClients) {
        int nextPage = _currentBannerIndex + 1;
        if (nextPage >= 5) {
          nextPage = 0;
          _pageController.animateToPage(
            nextPage,
            duration: const Duration(milliseconds: 400),
            curve: Curves.fastOutSlowIn,
          );
        } else {
          _pageController.animateToPage(
            nextPage,
            duration: const Duration(milliseconds: 800),
            curve: Curves.fastOutSlowIn,
          );
        }
      }
    });
  }

  Future<void> fetchUserData() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        if (mounted) setState(() => isLoading = false);
        return;
      }
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get().timeout(const Duration(seconds: 5));
      if (mounted) {
        setState(() {
          if (userDoc.exists) {
            user = UserModel.fromMap(userDoc.data() as Map<String, dynamic>);
          } else {
            // Tự động tạo profile nếu user đăng ký từ bản code cũ bị lỗi lưu nhầm DB
            user = UserModel(
              username: currentUser.email?.split('@')[0] ?? 'Người dùng',
              email: currentUser.email ?? '',
              password: '',
            );
            FirebaseFirestore.instance.collection('users').doc(currentUser.uid).set(user!.toMap());
          }
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;
    final bgColor = isDarkMode ? const Color(0xFF121212) : const Color(0xFFF5F7FA);
    final textColor = isDarkMode ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(isDarkMode),
                    const SizedBox(height: 16),
                    _buildStreamContent(isDarkMode, textColor),
                    const SizedBox(height: 80), // Padding cho bottom nav bar
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildHeader(bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 24,
                backgroundColor: Colors.teal,
                child: Icon(Icons.person, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Xin chào,", style: TextStyle(fontSize: 13, color: isDarkMode ? Colors.grey[400] : Colors.grey[600])),
                  Text(
                    user?.username ?? 'Người dùng',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white : Colors.black87),
                  ),
                ],
              ),
            ],
          ),
          Row(
            children: [
              _buildHeaderBadge(Icons.monetization_on, '${user?.coins ?? 0}', Colors.amber, () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AttendancePage())).then((_) => fetchUserData());
              }, isDarkMode),
              const SizedBox(width: 8),
              _buildHeaderBadge(Icons.diamond, 'VIP', Colors.green, () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const VipPage()));
              }, isDarkMode),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderBadge(IconData icon, String label, Color iconColor, VoidCallback onTap, bool isDarkMode) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.grey[800] : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            if (!isDarkMode)
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: iconColor),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: isDarkMode ? Colors.white : Colors.black87)),
          ],
        ),
      ),
    );
  }

  Widget _buildStreamContent(bool isDarkMode, Color textColor) {
    return StreamBuilder<List<Book>>(
      stream: _booksStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("Chưa có truyện nào."));
        }

        List<Book> books = snapshot.data!;
        // Lấy dữ liệu cho các mục
        List<Book> bannerBooks = books.take(5).toList();
        List<Book> newBooks = books.reversed.take(8).toList();
        List<Book> recommendBooks = books.where((b) => b.categories.contains("Fantasy") || b.categories.contains("Action")).toList();
        if (recommendBooks.isEmpty) recommendBooks = books.take(8).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBanner(bannerBooks, isDarkMode),
            const SizedBox(height: 24),
            _buildQuickCategories(isDarkMode, textColor),
            const SizedBox(height: 24),
            _buildHorizontalSection("Mới Cập Nhật", newBooks, isDarkMode, textColor),
            const SizedBox(height: 24),
            _buildHorizontalSection("Truyện Đề Cử", recommendBooks, isDarkMode, textColor),
          ],
        );
      },
    );
  }

  Widget _buildBanner(List<Book> books, bool isDarkMode) {
    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentBannerIndex = index;
              });
            },
            itemCount: books.length,
            itemBuilder: (context, index) {
              final book = books[index];
              return GestureDetector(
                onTap: () {
                  if (user != null) {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailPage(book: book, currentUser: user!)));
                  }
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5)),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(book.image, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(color: Colors.grey),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.black.withOpacity(0.8), Colors.transparent],
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 16,
                          left: 16,
                          right: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(8)),
                                child: const Text("HOT", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(height: 4),
                              Text(book.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                              Text(book.author, style: const TextStyle(color: Colors.white70, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(books.length, (index) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _currentBannerIndex == index ? 16 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: _currentBannerIndex == index ? Colors.teal : Colors.grey.withOpacity(0.4),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildQuickCategories(bool isDarkMode, Color textColor) {
    List<Map<String, dynamic>> cats = [
      {'icon': Icons.local_fire_department, 'name': 'Hot', 'color': Colors.redAccent, 'action': () {}},
      {'icon': Icons.new_releases, 'name': 'Mới', 'color': Colors.blueAccent, 'action': () {}},
      {'icon': Icons.lock_open, 'name': 'Mở khoá', 'color': Colors.orangeAccent, 'action': () {
        if (user != null) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => BuyBookPage(currentUser: user))).then((_) => fetchUserData());
        }
      }},
      {'icon': Icons.flash_on, 'name': 'Action', 'color': Colors.teal, 'action': () {}},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: cats.map((c) {
          return GestureDetector(
            onTap: c['action'],
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: isDarkMode ? Colors.grey[850] : Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      if (!isDarkMode) BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: Icon(c['icon'], color: c['color'], size: 28),
                ),
                const SizedBox(height: 8),
                Text(c['name'], style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.w500)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildHorizontalSection(String title, List<Book> books, bool isDarkMode, Color textColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
              Text("Xem thêm", style: TextStyle(fontSize: 13, color: isDarkMode ? Colors.tealAccent : Colors.teal, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 220,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: books.length,
            itemBuilder: (context, index) {
              final book = books[index];
              return GestureDetector(
                onTap: () {
                  if (user != null) {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailPage(book: book, currentUser: user!)));
                  }
                },
                child: Container(
                  width: 120,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          book.image,
                          width: 120,
                          height: 160,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(width: 120, height: 160, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(book.title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor), maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(book.author, style: const TextStyle(fontSize: 12, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
