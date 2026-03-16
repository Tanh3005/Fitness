import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Vui lòng đăng nhập')),
      );
    }

    return Scaffold(
      // Bỏ appBar ở đây vì MainScreen đã có AppBar chung rồi
      body: StreamBuilder<QuerySnapshot>(
        // Lấy dữ liệu đúng theo trường 'userId' (chữ I viết hoa)
        stream: FirebaseFirestore.instance
            .collection('bmi_records')
            .where('userId', isEqualTo: user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('Chưa có dữ liệu tiến độ.'),
            );
          }

          final docs = snapshot.data!.docs;

          // Sắp xếp thời gian từ cũ đến mới để vẽ biểu đồ
          docs.sort((a, b) {
            Timestamp t1 = a['timestamp'] ?? Timestamp.now();
            Timestamp t2 = b['timestamp'] ?? Timestamp.now();
            return t1.compareTo(t2);
          });

          List<FlSpot> spots = [];
          double minWeight = 200; // Giá trị lớn để tìm min
          double maxWeight = 0;

          for (int i = 0; i < docs.length; i++) {
            final data = docs[i].data() as Map<String, dynamic>;

            // Lấy đúng tên trường 'weight' từ Firebase của bạn
            double w = (data['weight'] ?? 0).toDouble();

            if (w < minWeight) minWeight = w;
            if (w > maxWeight) maxWeight = w;

            spots.add(FlSpot(i.toDouble(), w));
          }

          return Column(
            children: [
              // Biểu đồ
              Container(
                height: 250,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
                ),
                child: LineChart(
                  LineChartData(
                    gridData: const FlGridData(show: false),
                    titlesData: const FlTitlesData(
                      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: Colors.teal,
                        barWidth: 4,
                        belowBarData: BarAreaData(show: true, color: Colors.teal.withOpacity(0.1)),
                      ),
                    ],
                  ),
                ),
              ),
              const Text("Lịch sử cân nặng", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              // Danh sách chi tiết
              Expanded(
                child: ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    // Đảo ngược để cái mới nhất hiện lên đầu danh sách
                    final data = docs[docs.length - 1 - index].data() as Map<String, dynamic>;
                    final date = (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now();

                    return ListTile(
                      leading: const Icon(Icons.history, color: Colors.teal),
                      title: Text("${data['weight']} kg"),
                      subtitle: Text("Ngày: ${DateFormat('dd/MM/yyyy').format(date)} - BMI: ${data['bmi']}"),
                      trailing: Text("${data['status']}", style: const TextStyle(color: Colors.teal)),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}