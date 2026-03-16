import 'package:cloud_firestore/cloud_firestore.dart';

class AdminService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- QUẢN LÝ PREMIUM REQUESTS ---
  Future<void> approvePremiumRequest(String requestId, String userId) async {
    final batch = _db.batch();

    final reqRef = _db.collection('premium_requests').doc(requestId);
    batch.update(reqRef, {'status': 'approved'});

    final userRef = _db.collection('users').doc(userId);
    batch.update(userRef, {
      'isPremium': true,
      'premium_updated_at': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  Future<void> rejectPremiumRequest(String requestId) async {
    await _db.collection('premium_requests').doc(requestId).update({
      'status': 'rejected',
    });
  }

  // --- QUẢN LÝ USER ---
  Future<void> toggleUserPremium(String userId, bool isPremium) async {
    await _db.collection('users').doc(userId).update({
      'isPremium': isPremium,
      'premium_updated_at': isPremium ? FieldValue.serverTimestamp() : null,
    });
  }


  // Thêm bài tập mới
  Future<void> addExercise(Map<String, dynamic> data) async {
    // Không dùng 'return await' trực tiếp nếu muốn kiểu trả về là Future<void>
    await _db.collection('exercises').add(data);
  }

  // Thêm dinh dưỡng mới
  Future<void> addNutrition(Map<String, dynamic> data) async {
    await _db.collection('meal_plans').add(data);
  }
}