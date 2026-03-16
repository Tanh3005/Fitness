import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'change_password_screen.dart';

class CustomEndDrawer extends StatelessWidget {
  final VoidCallback onNavigateToProfile;

  const CustomEndDrawer({super.key, required this.onNavigateToProfile});

  void _showLogoutConfirm(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
              SizedBox(width: 10),
              Text('Xác nhận'),
            ],
          ),
          content: const Text('Bạn có chắc chắn muốn đăng xuất không?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();

                await FirebaseAuth.instance.signOut();
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('isLoggedIn', false);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Đăng xuất', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // Hàm hiển thị Popup Premium
  void _showPremiumDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 10,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.network(
                      'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=400&auto=format&fit=crop',
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const SizedBox(
                            height: 150,
                            child: Center(child: CircularProgressIndicator())
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'MỞ KHÓA PREMIUM',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.orange),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    '• Mở khóa tất cả bài tập nâng cao\n• Thực đơn dinh dưỡng chuẩn chuyên gia\n• Theo dõi tiến độ không giới hạn',
                    textAlign: TextAlign.left,
                    style: TextStyle(fontSize: 15, color: Colors.black87, height: 1.5),
                  ),
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.teal.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'Chỉ với 49.000 VNĐ',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Nút Gửi yêu cầu lên Admin
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final user = FirebaseAuth.instance.currentUser;
                        if (user == null) return;

                        // SỬA LỖI Ở ĐÂY: Khởi tạo messenger bằng 'ctx' TRƯỚC KHI pop
                        final messenger = ScaffoldMessenger.of(ctx);

                        // Đóng popup an toàn
                        Navigator.pop(ctx);

                        messenger.showSnackBar(
                          const SnackBar(content: Text('Đang gửi yêu cầu...')),
                        );

                        try {
                          final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
                          final userName = userDoc.data()?['name'] ?? 'Người dùng';

                          final existingReq = await FirebaseFirestore.instance
                              .collection('premium_requests')
                              .where('uid', isEqualTo: user.uid)
                              .where('status', isEqualTo: 'pending')
                              .get();

                          if (existingReq.docs.isNotEmpty) {
                            messenger.showSnackBar(
                              const SnackBar(content: Text('Bạn đã gửi yêu cầu rồi. Vui lòng chờ Admin duyệt!'), backgroundColor: Colors.orange),
                            );
                            return;
                          }

                          await FirebaseFirestore.instance.collection('premium_requests').add({
                            'uid': user.uid,
                            'email': user.email,
                            'name': userName,
                            'status': 'pending',
                            'timestamp': FieldValue.serverTimestamp(),
                          });

                          messenger.showSnackBar(
                            const SnackBar(content: Text('Đã gửi yêu cầu thành công!'), backgroundColor: Colors.green),
                          );
                        } catch (e) {
                          messenger.showSnackBar(
                            SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
                          );
                        }
                      },
                      icon: const Icon(Icons.send, color: Colors.white),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      label: const Text('Gửi yêu cầu nâng cấp', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 10),

                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Để sau', style: TextStyle(color: Colors.grey, fontSize: 16)),
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Drawer();

    return Drawer(
      child: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
          final name = data['name'] ?? 'Người dùng';
          final bmiStatus = data['latest_bmi_status'] ?? 'Chưa đo';
          final isPremium = data['isPremium'] ?? false; // <-- Lấy trạng thái Premium

          int days = 0;
          if (data['created_at'] != null) {
            final createdAt = (data['created_at'] as Timestamp).toDate();
            days = DateTime.now().difference(createdAt).inDays;
          }

          return Column(
            children: [
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(color: Colors.teal),
                currentAccountPicture: const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 40, color: Colors.teal),
                ),
                accountName: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                accountEmail: Text(user.email ?? ''),
              ),
              ListTile(
                leading: const Icon(Icons.monitor_weight, color: Colors.teal),
                title: const Text('BMI hiện tại'),
                trailing: Text(bmiStatus, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal)),
              ),
              ListTile(
                leading: const Icon(Icons.calendar_month, color: Colors.blue),
                title: const Text('Ngày tập luyện'),
                trailing: Text('${days == 0 ? "Ngày đầu" : "$days ngày"}'),
              ),
              const Divider(),

              // ẨN NÚT NÂNG CẤP NẾU ĐÃ LÀ PREMIUM
              if (!isPremium)
                ListTile(
                  leading: const Icon(Icons.star, color: Colors.amber),
                  title: const Text('Nâng cấp Premium', style: TextStyle(fontWeight: FontWeight.bold)),
                  onTap: () {
                    Navigator.pop(context);
                    _showPremiumDialog(context);
                  },
                ),

              ListTile(
                leading: const Icon(Icons.edit_document),
                title: const Text('Thay đổi thông tin'),
                onTap: () {
                  Navigator.pop(context);
                  onNavigateToProfile();
                },
              ),
              ListTile(
                leading: const Icon(Icons.lock_reset),
                title: const Text('Đổi mật khẩu'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ChangePasswordScreen()));
                },
              ),
              const Spacer(),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text('Đăng xuất', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                onTap: () => _showLogoutConfirm(context),
              ),
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }
}