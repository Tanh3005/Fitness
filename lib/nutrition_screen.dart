import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NutritionScreen extends StatelessWidget {
  final String bmiStatus;

  const NutritionScreen({super.key, required this.bmiStatus});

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
                        return const SizedBox(height: 150, child: Center(child: CircularProgressIndicator()));
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('MỞ KHÓA PREMIUM', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.orange)),
                  const SizedBox(height: 10),
                  const Text('• Mở khóa tất cả bài tập nâng cao\n• Thực đơn dinh dưỡng chuẩn chuyên gia\n• Theo dõi tiến độ không giới hạn', textAlign: TextAlign.left, style: TextStyle(fontSize: 15, color: Colors.black87, height: 1.5)),
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(color: Colors.teal.shade50, borderRadius: BorderRadius.circular(10)),
                    child: const Text('Chỉ với 49.000 VNĐ', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal)),
                  ),
                  const SizedBox(height: 20),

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
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Để sau', style: TextStyle(color: Colors.grey, fontSize: 16)))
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

    if (bmiStatus == 'Chưa xác định' || bmiStatus.isEmpty) {
      return _buildNoDataView();
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
      builder: (context, userSnapshot) {
        bool userPremium = false;
        if (userSnapshot.hasData && userSnapshot.data!.exists) {
          final userData = userSnapshot.data!.data() as Map<String, dynamic>;
          userPremium = userData['isPremium'] ?? false;
        }

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('meal_plans').where('category', isEqualTo: bmiStatus).snapshots(),
          builder: (context, mealSnapshot) {
            if (mealSnapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: Colors.teal));

            final docs = mealSnapshot.data?.docs ?? [];
            if (docs.isEmpty) return const Center(child: Text('Chưa có dữ liệu thực đơn cho thể trạng này.'));

            List<QueryDocumentSnapshot> sortedDocs = List.from(docs);
            sortedDocs.sort((a, b) {
              final dataA = a.data() as Map<String, dynamic>;
              final dataB = b.data() as Map<String, dynamic>;
              bool isLockedA = (dataA['isPremium'] ?? false) && !userPremium;
              bool isLockedB = (dataB['isPremium'] ?? false) && !userPremium;

              if (!isLockedA && isLockedB) return -1;
              if (isLockedA && !isLockedB) return 1;
              return 0;
            });

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  color: Colors.teal.shade50,
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Chế độ ăn cho: $bmiStatus', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal)),
                          const SizedBox(height: 5),
                          const Text('Kết hợp với bài tập để đạt hiệu quả.', style: TextStyle(color: Colors.black87, fontSize: 13)),
                        ],
                      ),
                      if (userPremium)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(12)),
                          child: const Text('PREMIUM', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: sortedDocs.length,
                    itemBuilder: (context, index) {
                      final data = sortedDocs[index].data() as Map<String, dynamic>;

                      bool isMealPremium = data['isPremium'] ?? false;
                      bool isLocked = isMealPremium && !userPremium;

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: InkWell(

                          // MỞ KHÓA SỰ KIỆN onTap: Bấm vào mục đã mở sẽ hiện thông báo
                          onTap: isLocked
                              ? () => _showPremiumDialog(context)
                              : () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Bạn đang xem chi tiết: ${data['meal']}'), backgroundColor: Colors.orange),
                            );
                          },

                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        if (isLocked)
                                          const Padding(padding: EdgeInsets.only(right: 8.0), child: Icon(Icons.lock, color: Colors.red, size: 20)),
                                        Text(isLocked ? 'Bữa ăn Premium' : (data['meal'] ?? ''), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange)),
                                      ],
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(color: Colors.orange.shade100, borderRadius: BorderRadius.circular(8)),
                                      child: Text(isLocked ? '???' : (data['calories'] ?? ''), style: TextStyle(color: Colors.orange.shade800, fontWeight: FontWeight.bold)),
                                    )
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(isLocked ? 'Hãy nâng cấp Premium' : (data['desc'] ?? ''), style: TextStyle(fontSize: 15, height: 1.4, color: isLocked ? Colors.red : Colors.black87, fontWeight: isLocked ? FontWeight.bold : FontWeight.normal)),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildNoDataView() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(20.0),
        child: Text('Vui lòng đo chỉ số BMI trước để chúng tôi lên thực đơn phù hợp với thể trạng của bạn nhé!', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey, height: 1.5)),
      ),
    );
  }
}