import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart'; // THÊM DÒNG NÀY
import 'firebase_options.dart';
import 'login_screen.dart';
import 'main_screen.dart';
import 'admin/admin_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Lấy trạng thái đăng nhập từ máy
  final prefs = await SharedPreferences.getInstance();
  final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

  runApp(FitnessApp(isLoggedIn: isLoggedIn));
}

class FitnessApp extends StatelessWidget {
  final bool isLoggedIn;
  const FitnessApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fitness App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true
      ),
      // Truyền biến isLoggedIn vào AuthGate
      home: AuthGate(initialLoggedIn: isLoggedIn),
    );
  }
}

class AuthGate extends StatelessWidget {
  final bool initialLoggedIn;
  const AuthGate({super.key, required this.initialLoggedIn});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Nếu Firebase báo chưa đăng nhập VÀ máy cũng chưa lưu trạng thái
        if (!snapshot.hasData && !initialLoggedIn) {
          return const LoginScreen();
        }

        // Đã đăng nhập hoặc máy tin là đã đăng nhập -> Kiểm tra Role
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(snapshot.data?.uid ?? FirebaseAuth.instance.currentUser?.uid)
              .get(),
          builder: (context, roleSnapshot) {
            if (roleSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }

            if (roleSnapshot.hasData && roleSnapshot.data!.exists) {
              String role = roleSnapshot.data!.get('role') ?? 'user';

              // Cập nhật lại SharedPreferences để đảm bảo đồng bộ
              _updateLocalLoginStatus(true);

              if (role == 'admin') {
                return const AdminScreen();
              } else {
                return const MainScreen();
              }
            }

            return const MainScreen();
          },
        );
      },
    );
  }

  // Hàm phụ để cập nhật trạng thái cục bộ
  Future<void> _updateLocalLoginStatus(bool status) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', status);
  }
}