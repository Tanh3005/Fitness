import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'admin_service.dart';
import 'admin_tabs.dart';
import 'library_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final AdminService _adminService = AdminService();
  int _currentIndex = 0;

  void _showLogoutConfirm() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận'),
        content: const Text('Bạn có chắc muốn đăng xuất?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('isLoggedIn', false);
              if (mounted) Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Đăng xuất', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      PremiumRequestsTab(
        onApprove: (reqId, uId) => _adminService.approvePremiumRequest(reqId, uId),
        onReject: (reqId) => _adminService.rejectPremiumRequest(reqId),
      ),
      const UserListTab(),
      const StatisticsTab(),
      const AddExerciseTab(),
      const AddNutritionTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        // Giữ nút mở Drawer ở đây
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),

      // KHÔI PHỤC THANH TRƯỢT BÊN PHẢI (EndDrawer)
      endDrawer: Drawer(
        child: Column(
          children: [
            const UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: Colors.teal),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.admin_panel_settings, size: 40, color: Colors.teal),
              ),
              accountName: Text('Hệ thống Quản trị', style: TextStyle(fontWeight: FontWeight.bold)),
              accountEmail: Text('admin@system.com'),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Tổng quan'),
              onTap: () => Navigator.pop(context),
            ),
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Đăng xuất', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              onTap: () {
                Navigator.pop(context); // Đóng drawer
                _showLogoutConfirm();    // Hiện thông báo
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),

      body: pages[_currentIndex],

      floatingActionButton: (_currentIndex == 3 || _currentIndex == 4)
          ? FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LibraryScreen()),
        ),
        label: const Text('Xem thư viện'),
        icon: const Icon(Icons.library_books),
        backgroundColor: Colors.indigo,
      )
          : null,

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.approval), label: 'Duyệt'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Users'),
          BottomNavigationBarItem(icon: Icon(Icons.pie_chart), label: 'Thống kê'),
          BottomNavigationBarItem(icon: Icon(Icons.fitness_center), label: 'Bài tập'),
          BottomNavigationBarItem(icon: Icon(Icons.restaurant), label: 'Dinh dưỡng'),
        ],
      ),
    );
  }
}