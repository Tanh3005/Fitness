import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'user_detail_screen.dart';

// ==========================================
// 1. TAB: DUYỆT YÊU CẦU PREMIUM
// ==========================================
class PremiumRequestsTab extends StatelessWidget {
  final Function(String, String) onApprove;
  final Function(String) onReject;

  const PremiumRequestsTab({super.key, required this.onApprove, required this.onReject});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity, padding: const EdgeInsets.all(16), color: Colors.teal.shade50,
          child: const Text('Danh sách chờ duyệt', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal)),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('premium_requests').where('status', isEqualTo: 'pending').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('Không có yêu cầu nào.'));

              List<QueryDocumentSnapshot> docs = List.from(snapshot.data!.docs);
              docs.sort((a, b) {
                var timeA = (a.data() as Map)['timestamp'] as Timestamp?;
                var timeB = (b.data() as Map)['timestamp'] as Timestamp?;
                if (timeA == null || timeB == null) return 0;
                return timeA.compareTo(timeB);
              });

              return ListView.builder(
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  var data = docs[index].data() as Map<String, dynamic>;
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    child: ListTile(
                      leading: const CircleAvatar(backgroundColor: Colors.orange, child: Icon(Icons.star, color: Colors.white)),
                      title: Text(data['name'] ?? 'No Name', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(data['email'] ?? ''),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(icon: const Icon(Icons.close, color: Colors.red), onPressed: () => onReject(docs[index].id)),
                          IconButton(icon: const Icon(Icons.check_circle, color: Colors.green, size: 30), onPressed: () => onApprove(docs[index].id, data['uid'])),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// ==========================================
// 2. TAB: DANH SÁCH USER (SEARCH & FILTER)
// ==========================================
class UserListTab extends StatefulWidget {
  const UserListTab({super.key});

  @override
  State<UserListTab> createState() => _UserListTabState();
}

class _UserListTabState extends State<UserListTab> {
  String searchQuery = "";
  String filterType = "All"; // "All", "Premium", "Free"

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          color: Colors.white,
          child: Column(
            children: [
              TextField(
                onChanged: (value) => setState(() => searchQuery = value.toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Tìm theo tên hoặc email...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  fillColor: Colors.grey[100],
                  filled: true,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _filterChip("Tất cả", "All"),
                  _filterChip("Premium", "Premium"),
                  _filterChip("Miễn phí", "Free"),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('Không có dữ liệu.'));

              var filteredDocs = snapshot.data!.docs.where((doc) {
                var data = doc.data() as Map<String, dynamic>;
                if (data['role'] == 'admin') return false;

                bool matchesSearch = (data['name'] ?? "").toLowerCase().contains(searchQuery) ||
                    (data['email'] ?? "").toLowerCase().contains(searchQuery);
                bool matchesFilter = filterType == "All" ||
                    (filterType == "Premium" && data['isPremium'] == true) ||
                    (filterType == "Free" && data['isPremium'] != true);

                return matchesSearch && matchesFilter;
              }).toList();

              if (filteredDocs.isEmpty) return const Center(child: Text('Không tìm thấy người dùng.'));

              return ListView.builder(
                itemCount: filteredDocs.length,
                itemBuilder: (context, index) {
                  var data = filteredDocs[index].data() as Map<String, dynamic>;
                  bool isPremium = data['isPremium'] ?? false;
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    elevation: 2,
                    child: ListTile(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => UserDetailScreen(userId: filteredDocs[index].id, userData: data))),
                      leading: CircleAvatar(
                        backgroundColor: isPremium ? Colors.orange : Colors.grey[400],
                        child: const Icon(Icons.person, color: Colors.white),
                      ),
                      title: Text(data['name'] ?? 'No Name', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(data['email'] ?? ''),
                      trailing: isPremium
                          ? const Icon(Icons.workspace_premium, color: Colors.orange)
                          : const Icon(Icons.arrow_forward_ios, size: 14),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _filterChip(String label, String type) {
    bool isSelected = filterType == type;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (bool selected) { if (selected) setState(() => filterType = type); },
      selectedColor: Colors.teal,
      labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
    );
  }
}

// ==========================================
// 3. TAB: THỐNG KÊ (DASHBOARD & CHART)
// ==========================================
class StatisticsTab extends StatelessWidget {
  const StatisticsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData) return const Center(child: Text('Không có dữ liệu.'));

        final allDocs = snapshot.data!.docs;

        // --- Xử lý dữ liệu biểu đồ ---
        Map<String, int> registrationsPerMonth = {};
        for (var doc in allDocs) {
          final data = doc.data() as Map<String, dynamic>;
          if (data['role'] == 'admin') continue;
          if (data['created_at'] != null) {
            DateTime date = (data['created_at'] as Timestamp).toDate();
            String monthKey = DateFormat('MM/yy').format(date);
            registrationsPerMonth[monthKey] = (registrationsPerMonth[monthKey] ?? 0) + 1;
          }
        }

        List<String> sortedMonths = registrationsPerMonth.keys.toList();
        sortedMonths.sort((a, b) => DateFormat('MM/yy').parse(a).compareTo(DateFormat('MM/yy').parse(b)));

        List<FlSpot> spots = [];
        for (int i = 0; i < sortedMonths.length; i++) {
          spots.add(FlSpot(i.toDouble(), registrationsPerMonth[sortedMonths[i]]!.toDouble()));
        }

        // --- Tính toán số liệu ---
        final userDocs = allDocs.where((doc) => (doc.data() as Map)['role'] != 'admin').toList();
        int total = userDocs.length;
        int premium = userDocs.where((doc) => (doc.data() as Map)['isPremium'] == true).length;
        double ratio = total == 0 ? 0 : premium / total;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Số liệu tổng quan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal)),
              const SizedBox(height: 15),
              _buildStatCard('Tổng người dùng', '$total', Icons.groups, Colors.blue),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _buildStatCard('Premium', '$premium', Icons.star, Colors.orange)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildStatCard('Free', '${total - premium}', Icons.person, Colors.grey)),
                ],
              ),
              const SizedBox(height: 20),

              // Thẻ Tỷ lệ
              Card(
                elevation: 4, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  title: const Text('Tỉ lệ tài khoản Premium'),
                  trailing: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(value: ratio, strokeWidth: 6, color: Colors.orange, backgroundColor: Colors.grey.shade200),
                      Text('${(ratio * 100).toStringAsFixed(1)}%', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),
              const Text('Tăng trưởng người dùng', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal)),
              const SizedBox(height: 15),

              // Biểu đồ
              if (spots.isNotEmpty)
                Container(
                  height: 250,
                  padding: const EdgeInsets.only(right: 20, top: 20),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: FlTitlesData(
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (val, meta) {
                          int idx = val.toInt();
                          return idx < sortedMonths.length ? Text(sortedMonths[idx], style: const TextStyle(fontSize: 10)) : const SizedBox();
                        })),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [LineChartBarData(spots: spots, isCurved: true, color: Colors.teal, barWidth: 4, belowBarData: BarAreaData(show: true, color: Colors.teal.withOpacity(0.1)))],
                    ),
                  ),
                ) else const Center(child: Text("Đang cập nhật dữ liệu biểu đồ...")),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String title, String val, IconData icon, Color color) {
    return Card(
      elevation: 4, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(color: Colors.black54)),
            Text(val, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 4. TAB: THÊM BÀI TẬP
// ==========================================
class AddExerciseTab extends StatefulWidget {
  const AddExerciseTab({super.key});
  @override
  State<AddExerciseTab> createState() => _AddExerciseTabState();
}

class _AddExerciseTabState extends State<AddExerciseTab> {
  final _nameCtrl = TextEditingController();
  final _durCtrl = TextEditingController();
  String _cat = 'Bình thường';
  bool _isPre = false;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            value: _cat,
            items: ['Thiếu cân', 'Bình thường', 'Thừa cân', 'Béo phì'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) => setState(() => _cat = v!),
            decoration: const InputDecoration(labelText: 'Thể trạng mục tiêu', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 15),
          TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Tên bài tập', border: OutlineInputBorder())),
          const SizedBox(height: 15),
          TextField(controller: _durCtrl, decoration: const InputDecoration(labelText: 'Thời lượng/Số lần', border: OutlineInputBorder())),
          SwitchListTile(title: const Text('Yêu cầu tài khoản Premium'), value: _isPre, onChanged: (v) => setState(() => _isPre = v)),
          const SizedBox(height: 20),
          ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: Colors.teal, foregroundColor: Colors.white),
              onPressed: () async {
                await FirebaseFirestore.instance.collection('exercises').add({'category': _cat, 'name': _nameCtrl.text, 'duration': _durCtrl.text, 'isPremium': _isPre});
                _nameCtrl.clear(); _durCtrl.clear();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã thêm bài tập mới!')));
              },
              child: const Text('LƯU BÀI TẬP')
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 5. TAB: THÊM DINH DƯỠNG
// ==========================================
class AddNutritionTab extends StatefulWidget {
  const AddNutritionTab({super.key});
  @override
  State<AddNutritionTab> createState() => _AddNutritionTabState();
}

class _AddNutritionTabState extends State<AddNutritionTab> {
  final _mealCtrl = TextEditingController();
  final _calCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _cat = 'Bình thường';
  bool _isPre = false;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            value: _cat,
            items: ['Thiếu cân', 'Bình thường', 'Thừa cân', 'Béo phì'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) => setState(() => _cat = v!),
            decoration: const InputDecoration(labelText: 'Thể trạng mục tiêu', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 15),
          TextField(controller: _mealCtrl, decoration: const InputDecoration(labelText: 'Tên bữa ăn', border: OutlineInputBorder())),
          const SizedBox(height: 15),
          TextField(controller: _calCtrl, decoration: const InputDecoration(labelText: 'Lượng Calo', border: OutlineInputBorder())),
          const SizedBox(height: 15),
          TextField(controller: _descCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Mô tả/Thành phần', border: OutlineInputBorder())),
          SwitchListTile(title: const Text('Yêu cầu tài khoản Premium'), value: _isPre, onChanged: (v) => setState(() => _isPre = v)),
          const SizedBox(height: 20),
          ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: Colors.orange, foregroundColor: Colors.white),
              onPressed: () async {
                await FirebaseFirestore.instance.collection('meal_plans').add({'category': _cat, 'meal': _mealCtrl.text, 'calories': _calCtrl.text, 'desc': _descCtrl.text, 'isPremium': _isPre});
                _mealCtrl.clear(); _calCtrl.clear(); _descCtrl.clear();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã thêm dinh dưỡng mới!')));
              },
              child: const Text('LƯU DINH DƯỠNG')
          ),
        ],
      ),
    );
  }
}