import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:study_app/listhome/attendance_page.dart';
import 'package:study_app/listhome/buybook_page.dart';
import 'package:study_app/models/usermodel.dart';
import 'package:study_app/search/search.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_auth/firebase_auth.dart';
// ignore: depend_on_referenced_packages
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:study_app/vip/vippage.dart';

import '../darkmode.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int currentPageIndex = 0;

  bool isDarkMode = false; // trạng thái bật tắt

  //cập nhật 2 thông số để xác định sách đã mở và tổng số sách trong book vipvip
  int unlockedCount = 0;
  int totalCount = 0;

  UserModel? user;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUserData(); // Gọi hàm tải dữ liệu khi widget khởi tạo
  }

  //hàm fetch data để lấy dữ liệu từ firestore
  Future<void> fetchUserData() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        if (mounted) {
          setState(() {
            user = null;
            isLoading = false;
          });
        }
        return;
      }

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      // Lấy danh sách ID sách đã mở khóa
      final unlockedSnap = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .collection('unlockedBooks')
          .get();

      // Lấy tất cả sách cần xu để mở
      final lockedBooksSnap = await FirebaseFirestore.instance
          .collection('books')
          .where('lock', isEqualTo: true)
          .where('price', isGreaterThan: 0)
          .get();

      // Lọc sách đã mở khóa trong danh sách cần xu
      final unlockedBookIds = unlockedSnap.docs.map((doc) => doc.id).toSet();
      final unlockedLockedBooks = lockedBooksSnap.docs
          .where((doc) => unlockedBookIds.contains(doc.id))
          .toList();

      if (mounted) {
        setState(() {
          user = userDoc.exists
              ? UserModel.fromMap(userDoc.data() as Map<String, dynamic>)
              : null;
          unlockedCount = unlockedLockedBooks.length;
          totalCount = lockedBooksSnap.size;
          isLoading = false;
        });
      }
    } catch (e) {
      print("Lỗi khi lấy dữ liệu Firestore: $e");
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể tải dữ liệu người dùng')),
        );
      }
    }
  }

  void handleSearch() {
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => const Search()));
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    double height = MediaQuery.of(context).size.height;
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.black : const Color(0xFFF8F9FA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Premium App Bar Header
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.deepPurple, Colors.deepPurpleAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepPurple.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Xin chào,",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                        Row(
                          children: [
                            ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const AttendancePage()),
                                ).then((_) => fetchUserData());
                              },
                              icon: const Icon(Icons.add_circle, color: Colors.amber, size: 20),
                              label: Text('${user?.coins ?? 0}', style: const TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.deepPurple,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const VipPage()),
                                );
                              },
                              icon: const Icon(Icons.diamond, color: Colors.amber, size: 20),
                              label: const Text("VIP", style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.deepPurple,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user?.username ?? 'Người dùng',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Level Progress
              _buildCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.color_lens, color: isDarkMode ? Colors.amber : Colors.deepPurpleAccent, size: 28),
                        const SizedBox(width: 12),
                        Text(
                          "Chế độ hiển thị",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDarkMode ? Colors.white : Colors.black87,
                          ),
                        )
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
                        });
                      },
                      icon: Icon(isDarkMode ? Icons.wb_sunny : Icons.nightlight_round, size: 18),
                      label: Text(isDarkMode ? 'Sáng' : 'Tối'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDarkMode ? Colors.amber : Colors.deepPurple,
                        foregroundColor: isDarkMode ? Colors.black : Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Book Stats
              _buildCard(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.deepPurple.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Icons.menu_book_rounded, color: isDarkMode ? Colors.deepPurple[200] : Colors.deepPurpleAccent, size: 24),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('$unlockedCount / $totalCount Truyện',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16,
                                      color: isDarkMode ? Colors.white : Colors.black87,)),
                                const SizedBox(height: 4),
                                Text('Đã mở khóa',
                                  style: TextStyle(
                                    color: isDarkMode ? Colors.white70 : Colors.black54, fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        IconButton(
                          icon: Icon(Icons.arrow_forward_ios, size: 16, color: isDarkMode ? Colors.white54 : Colors.black54,),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BuyBookPage(currentUser: user),
                              ),
                            ).then((_) => fetchUserData());
                          },
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(height: 1),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStat(icon: Icons.auto_stories, label: 'Đã đọc', value: '14'),
                        Container(width: 1, height: 40, color: Colors.grey.withOpacity(0.2)),
                        _buildStat(icon: Icons.timer, label: 'Thời gian', value: '40 phút'),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Info Section
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Thông tin ứng dụng',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: isDarkMode ? Colors.white : Colors.black87,),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoItem(
                      icon: Icons.info_outline,
                      title: 'Về chúng tôi',
                      content: 'Trải nghiệm đọc truyện đỉnh cao mọi lúc, mọi nơi.',
                    ),
                    _buildInfoItem(
                      icon: Icons.contact_support_outlined,
                      title: 'Liên hệ',
                      content: 'Email: contact@nettruyen.com\nHotline: 0123 456 789',
                    ),
                    _buildInfoItem(
                      icon: Icons.star_border_rounded,
                      title: 'Đánh giá ứng dụng',
                      content: 'Hãy để lại đánh giá 5 sao nếu bạn yêu thích.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 80), // Padding for floating bottom nav
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: isDarkMode ? Colors.black.withOpacity(0.3) : Colors.deepPurple.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: isDarkMode ? Colors.white.withOpacity(0.05) : Colors.transparent,
        )
      ),
      child: child,
    );
  }

  Widget _buildStat({required IconData icon, required String label, required String value}) {
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.deepPurple.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 24,
              color: isDarkMode ? Colors.deepPurple[200] : Colors.deepPurpleAccent),
        ),
        const SizedBox(height: 12),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16,
          color: isDarkMode ? Colors.white : Colors.black87,)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black54, fontSize: 13),),
      ],
    );
  }

  Widget _buildInfoItem({required IconData icon, required String title, required String content}) {
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.deepPurple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: isDarkMode ? Colors.deepPurple[200] : Colors.deepPurpleAccent, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15,
                  color: isDarkMode ? Colors.white : Colors.black87,)),
                const SizedBox(height: 6),
                Text(content, style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black54, height: 1.4, fontSize: 13),),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
