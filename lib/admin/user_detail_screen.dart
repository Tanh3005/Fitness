import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserDetailScreen extends StatefulWidget {
  final String userId;
  final Map<String, dynamic> userData;

  const UserDetailScreen({super.key, required this.userId, required this.userData});

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  late bool isPremium;

  @override
  void initState() {
    super.initState();
    // Khởi tạo trạng thái ban đầu từ dữ liệu nhận được
    isPremium = widget.userData['isPremium'] ?? false;
  }

  // Hàm xử lý cập nhật quyền Premium lên Firebase
  Future<void> _updatePremiumStatus(bool val) async {
    setState(() => isPremium = val);
    try {
      await FirebaseFirestore.instance.collection('users').doc(widget.userId).update({
        'isPremium': val,
        'premium_updated_at': val ? FieldValue.serverTimestamp() : null
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cập nhật thành công!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi cập nhật: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Xử lý hiển thị ngày nâng cấp nếu có
    String premiumDateStr = 'Chưa nâng cấp';
    if (isPremium && widget.userData['premium_updated_at'] != null) {
      DateTime date = (widget.userData['premium_updated_at'] as Timestamp).toDate();
      premiumDateStr =
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết tài khoản'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 1. Avatar và Thông tin cơ bản
            const Center(
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.blue,
                child: Icon(Icons.person, size: 50, color: Colors.white),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.userData['name'] ?? 'Không tên',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              widget.userData['email'] ?? 'Không có email',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 30),

            // 2. Thẻ hiển thị chi tiết (Card)
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.monitor_weight, color: Colors.teal),
                    title: const Text('Thể trạng BMI gần nhất'),
                    trailing: Text(
                      widget.userData['latest_bmi_status'] ?? 'Chưa đo',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
                    ),
                  ),
                  const Divider(height: 0),
                  ListTile(
                    leading: const Icon(Icons.access_time, color: Colors.blue),
                    title: const Text('Ngày nâng cấp Premium'),
                    subtitle: Text(premiumDateStr),
                  ),
                  const Divider(height: 0),

                  // 3. Công tắc bật/tắt Premium
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: SwitchListTile(
                      title: const Text(
                        'Quyền Premium',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
                      ),
                      subtitle: const Text('Gạt để cấp hoặc tước quyền VIP'),
                      value: isPremium,
                      activeColor: Colors.orange,
                      onChanged: _updatePremiumStatus,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
            // Nút quay lại (Tùy chọn)
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              child: const Text('Quay lại danh sách'),
            )
          ],
        ),
      ),
    );
  }
}