import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Thêm import này để lấy ID người dùng thật

class BmiScreen extends StatefulWidget {
  final Function(String) onBmiCalculated;
  final VoidCallback onNavigateToExercises; // Thêm biến này để nhận lệnh chuyển về tab Bài tập

  const BmiScreen({
    super.key,
    required this.onBmiCalculated,
    required this.onNavigateToExercises, // Yêu cầu biến này trong constructor
  });

  @override
  State<BmiScreen> createState() => _BmiScreenState();
}

class _BmiScreenState extends State<BmiScreen> {
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();

  double? _bmiResult;
  String _bmiStatus = '';
  Color _statusColor = Colors.black;

  void _calculateBMI() async {
    FocusManager.instance.primaryFocus?.unfocus();

    double? height = double.tryParse(_heightController.text);
    double? weight = double.tryParse(_weightController.text);

    if (height != null && weight != null && height > 0 && weight > 0) {
      double heightInMeters = height / 100;
      double bmi = weight / (heightInMeters * heightInMeters);

      String status;
      Color color;

      if (bmi < 18.5) {
        status = "Thiếu cân";
        color = Colors.orange;
      } else if (bmi >= 18.5 && bmi < 24.9) {
        status = "Bình thường";
        color = Colors.green;
      } else if (bmi >= 25 && bmi < 29.9) {
        status = "Thừa cân";
        color = Colors.orange;
      } else {
        status = "Béo phì";
        color = Colors.red;
      }

      setState(() {
        _bmiResult = bmi;
        _bmiStatus = status;
        _statusColor = color;
      });

      // LƯU DỮ LIỆU LÊN FIREBASE FIRESTORE
      try {
        // Lấy chính xác ID của user đang đăng nhập hiện tại
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) throw Exception('Người dùng chưa đăng nhập!');
        String currentUserId = user.uid; // ĐÂY LÀ CHÌA KHÓA: Lấy UID thật (Nbc3qs...)

        // 1. Lưu vào lịch sử bmi_records
        await FirebaseFirestore.instance.collection('bmi_records').add({
          'userId': currentUserId,
          'height': height,
          'weight': weight,
          'bmi': double.parse(bmi.toStringAsFixed(1)),
          'status': status,
          'timestamp': FieldValue.serverTimestamp(),
        });

        // 2. CẬP NHẬT TRẠNG THÁI VÀO THẲNG BẢNG USERS ĐỂ LẦN SAU MỞ APP NÓ NHỚ
        await FirebaseFirestore.instance.collection('users').doc(currentUserId).set({
          'latest_bmi_status': status, // Lưu lại trạng thái mới nhất
        }, SetOptions(merge: true)); // Dùng SetOptions(merge: true) để không làm mất tên, email cũ

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đã lưu kết quả vào tài khoản của bạn!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Lỗi khi lưu: $e'), backgroundColor: Colors.red),
          );
        }
      }

      // Gửi status về MainScreen
      widget.onBmiCalculated(status);

    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập chiều cao và cân nặng hợp lệ!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(title: const Text('Tính chỉ số BMI')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _heightController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Chiều cao (cm)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.height),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _weightController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Cân nặng (kg)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.monitor_weight),
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _calculateBMI,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
              ),
              child: const Text('Tính BMI', style: TextStyle(fontSize: 18)),
            ),
            const SizedBox(height: 40),

            // Khối hiển thị kết quả và nút Bắt đầu luyện tập
            if (_bmiResult != null) ...[
              Text(
                'BMI của bạn: ${_bmiResult!.toStringAsFixed(1)}',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                'Tình trạng: $_bmiStatus',
                style: TextStyle(fontSize: 20, color: _statusColor, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 30),

              // NÚT BẤM CHUYỂN TRANG MỚI THÊM
              ElevatedButton.icon(
                onPressed: widget.onNavigateToExercises, // Gọi lệnh chuyển tab
                icon: const Icon(Icons.fitness_center),
                label: const Text('Bắt đầu luyện tập nào!', style: TextStyle(fontSize: 18)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange, // Màu cam nổi bật
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}