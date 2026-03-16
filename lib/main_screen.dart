import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Đảm bảo import đầy đủ các file màn hình
import 'exercise_list_screen.dart';
import 'bmi_screen.dart';
import 'timer_screen.dart';
import 'custom_end_drawer.dart';
import 'profile_screen.dart';
import 'progress_screen.dart'; // Trang Biểu đồ
import 'nutrition_screen.dart'; // Trang Thực đơn

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  String _currentBmiStatus = 'Chưa xác định';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();

        if (userDoc.exists && userDoc.data()!.containsKey('latest_bmi_status')) {
          setState(() {
            _currentBmiStatus = userDoc.data()!['latest_bmi_status'];
            _selectedIndex = 0;
            _isLoading = false;
          });
          return;
        }
      } catch (e) {
        debugPrint('Lỗi tải dữ liệu: $e');
      }
    }

    setState(() {
      _selectedIndex = 1;
      _isLoading = false;
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _updateBmiStatus(String status) {
    setState(() {
      _currentBmiStatus = status;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.teal)),
      );
    }

    // DANH SÁCH 5 MÀN HÌNH TƯƠNG ỨNG VỚI 5 ICON
    final List<Widget> pages = [
      ExerciseListScreen(
        bmiStatus: _currentBmiStatus,
        onNavigateToBmi: () => _onItemTapped(1),
      ),
      BmiScreen(
        onBmiCalculated: _updateBmiStatus,
        onNavigateToExercises: () => _onItemTapped(0),
      ),
      const TimerScreen(),
      const ProgressScreen(), // Màn hình Tiến độ (Index 3)
      NutritionScreen(bmiStatus: _currentBmiStatus), // Màn hình Thực đơn (Index 4)
    ];

    // TIÊU ĐỀ CHO 5 MÀN HÌNH
    final List<String> titles = [
      'Danh sách bài tập',
      'Tính chỉ số BMI',
      'Bấm giờ tập luyện',
      'Biểu đồ tiến độ',
      'Thực đơn dinh dưỡng',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_selectedIndex], style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),

      endDrawer: CustomEndDrawer(
        onNavigateToProfile: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ProfileScreen()),
          );
        },
      ),

      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        // Dùng 'fixed' để hiển thị đủ 5 icon kèm nhãn chữ rõ ràng
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.fitness_center), label: 'Bài tập'),
          BottomNavigationBarItem(icon: Icon(Icons.calculate), label: 'BMI'),
          BottomNavigationBarItem(icon: Icon(Icons.timer), label: 'Bấm giờ'),
          BottomNavigationBarItem(icon: Icon(Icons.show_chart), label: 'Tiến độ'),
          BottomNavigationBarItem(icon: Icon(Icons.restaurant), label: 'Dinh dưỡng'),
        ],
      ),
    );
  }
}