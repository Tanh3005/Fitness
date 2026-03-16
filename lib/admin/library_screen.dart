import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quản lý Thư viện', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
          elevation: 0,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelStyle: TextStyle(fontWeight: FontWeight.bold),
            tabs: [
              Tab(icon: Icon(Icons.fitness_center), text: 'BÀI TẬP'),
              Tab(icon: Icon(Icons.restaurant), text: 'DINH DƯỠNG'),
            ],
          ),
        ),
        body: Container(
          color: Colors.grey[100],
          child: const TabBarView(
            children: [
              _LibraryList(collection: 'exercises', type: 'exercise'),
              _LibraryList(collection: 'meal_plans', type: 'nutrition'),
            ],
          ),
        ),
      ),
    );
  }
}

class _LibraryList extends StatefulWidget {
  final String collection;
  final String type;

  const _LibraryList({required this.collection, required this.type});

  @override
  State<_LibraryList> createState() => _LibraryListState();
}

class _LibraryListState extends State<_LibraryList> {
  // Biến lưu trạng thái bộ lọc: "Tất cả" là mặc định
  String selectedFilter = "Tất cả";
  final List<String> categories = ["Tất cả", "Thiếu cân", "Bình thường", "Thừa cân", "Béo phì"];

  // Hàm xóa tài liệu
  void _deleteDoc(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Dữ liệu này sẽ bị xóa vĩnh viễn khỏi hệ thống.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection(widget.collection).doc(docId).delete();
              if (mounted) Navigator.pop(ctx);
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // Hàm mở form chỉnh sửa
  void _showEditSheet(BuildContext context, String docId, Map<String, dynamic> currentData) {
    final nameController = TextEditingController(text: currentData['name'] ?? currentData['meal']);
    final subController = TextEditingController(text: currentData['duration'] ?? currentData['calories']);
    final descController = TextEditingController(text: currentData['desc'] ?? '');
    String editCategory = currentData['category'] ?? 'Bình thường';
    bool isPremium = currentData['isPremium'] ?? false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 20, right: 20, top: 20
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Chỉnh sửa ${widget.type == 'exercise' ? 'Bài tập' : 'Dinh dưỡng'}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  value: editCategory,
                  decoration: const InputDecoration(labelText: 'Thể trạng', border: OutlineInputBorder()),
                  items: categories.where((c) => c != "Tất cả").map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) => setModalState(() => editCategory = v!),
                ),
                const SizedBox(height: 15),
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Tên gọi', border: OutlineInputBorder())),
                const SizedBox(height: 15),
                TextField(controller: subController, decoration: InputDecoration(labelText: widget.type == 'exercise' ? 'Thời lượng' : 'Calo', border: const OutlineInputBorder())),
                if (widget.type == 'nutrition') ...[
                  const SizedBox(height: 15),
                  TextField(controller: descController, maxLines: 2, decoration: const InputDecoration(labelText: 'Mô tả', border: OutlineInputBorder())),
                ],
                SwitchListTile(
                  title: const Text('Yêu cầu Premium'),
                  value: isPremium,
                  activeColor: Colors.orange,
                  onChanged: (v) => setModalState(() => isPremium = v),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    Map<String, dynamic> updateData = {
                      'category': editCategory,
                      'isPremium': isPremium,
                    };
                    if (widget.type == 'exercise') {
                      updateData['name'] = nameController.text;
                      updateData['duration'] = subController.text;
                    } else {
                      updateData['meal'] = nameController.text;
                      updateData['calories'] = subController.text;
                      updateData['desc'] = descController.text;
                    }
                    await FirebaseFirestore.instance.collection(widget.collection).doc(docId).update(updateData);
                    if (mounted) Navigator.pop(ctx);
                  },
                  child: const Text('CẬP NHẬT'),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // THANH BỘ LỌC (Filter Chips)
        Container(
          height: 60,
          padding: const EdgeInsets.symmetric(vertical: 8),
          color: Colors.white,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              bool isSelected = selectedFilter == categories[index];
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(categories[index]),
                  selected: isSelected,
                  selectedColor: Colors.indigo,
                  labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
                  onSelected: (bool selected) {
                    if (selected) {
                      setState(() => selectedFilter = categories[index]);
                    }
                  },
                ),
              );
            },
          ),
        ),

        // DANH SÁCH DỮ LIỆU
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection(widget.collection).orderBy('category').snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

              // Lọc dữ liệu theo selectedFilter
              var docs = snapshot.data!.docs;
              if (selectedFilter != "Tất cả") {
                docs = docs.where((doc) => (doc.data() as Map)['category'] == selectedFilter).toList();
              }

              if (docs.isEmpty) return const Center(child: Text('Không có dữ liệu cho mục này.'));

              return ListView.builder(
                padding: const EdgeInsets.all(10),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  var doc = docs[index];
                  var data = doc.data() as Map<String, dynamic>;
                  bool isPre = data['isPremium'] ?? false;

                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: isPre ? Colors.orange[100] : Colors.teal[100],
                        child: Icon(
                          widget.type == 'exercise' ? Icons.fitness_center : Icons.restaurant,
                          color: isPre ? Colors.orange : Colors.teal,
                        ),
                      ),
                      title: Text(data['name'] ?? data['meal'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Thể trạng: ${data['category']}'),
                          Text('${widget.type == 'exercise' ? 'Thời lượng' : 'Năng lượng'}: ${data['duration'] ?? data['calories']}'),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isPre) const Icon(Icons.star, color: Colors.orange, size: 20),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _showEditSheet(context, doc.id, data),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () => _deleteDoc(context, doc.id),
                          ),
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