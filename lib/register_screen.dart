import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController(); // Thêm ô xác nhận mật khẩu
  bool _isLoading = false;

  Future<void> _register() async {
    // 1. Kiểm tra mật khẩu và xác nhận mật khẩu có khớp không
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mật khẩu xác nhận không khớp!'),
          backgroundColor: Colors.red,
        ),
      );
      return; // Dừng lại, không chạy tiếp xuống dưới
    }

    // 2. Kiểm tra độ dài mật khẩu (Firebase yêu cầu tối thiểu 6 ký tự)
    if (_passwordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mật khẩu phải có ít nhất 6 ký tự!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 3. Tạo tài khoản trên Firebase Auth
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // 4. Tạo hồ sơ trên Firestore
      await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'role': 'user',
        'isPremium': false, // <-- TRƯỜNG ẨN MẶC ĐỊNH MỚI THÊM VÀO ĐÂY
        'created_at': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đăng ký thành công!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context); // Quay lại màn hình Login
      }

    } on FirebaseAuthException catch (e) {
      setState(() => _isLoading = false);
      print('=== LỖI FIREBASE AUTH: ${e.code} - ${e.message} ==='); // In ra console để debug

      String errorMessage = 'Lỗi xác thực: ${e.message}';
      if (e.code == 'email-already-in-use') {
        errorMessage = 'Email này đã được đăng ký. Vui lòng dùng email khác!';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'Định dạng email không hợp lệ.';
      } else if (e.code == 'network-request-failed') {
        errorMessage = 'Lỗi kết nối mạng. Vui lòng kiểm tra lại wifi/3G.';
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      print('=== LỖI HỆ THỐNG KHÁC: $e ==='); // In ra console để debug

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // Giải phóng bộ nhớ khi đóng màn hình
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đăng ký tài khoản')),
      body: SingleChildScrollView( // Thêm SingleChildScrollView để không bị lỗi tràn màn hình khi mở bàn phím
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Họ và tên', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person))
            ),
            const SizedBox(height: 15),
            TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder(), prefixIcon: Icon(Icons.email))
            ),
            const SizedBox(height: 15),
            TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Mật khẩu', border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock))
            ),
            const SizedBox(height: 15),
            // Ô nhập xác nhận mật khẩu mới
            TextField(
                controller: _confirmPasswordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Xác nhận mật khẩu', border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock_clock))
            ),
            const SizedBox(height: 30),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
              onPressed: _register,
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white
              ),
              child: const Text('Đăng ký', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}