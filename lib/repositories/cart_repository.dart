import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart'; // Để dùng OrderItem

class CartRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 1. Lưu (Ghi đè) giỏ hàng lên Firebase
  Future<void> updateCart(String customerId, List<OrderItem> items) async {
    await _firestore.collection('carts').doc(customerId).set({
      'items': items.map((e) => e.toMap()).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // 2. Tải giỏ hàng về từ Firebase
  Future<List<OrderItem>> getCart(String customerId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('carts').doc(customerId).get();
      if (doc.exists && doc.data() != null) {
        List<dynamic> data = doc.get('items');
        return data.map((e) => OrderItem.fromMap(e)).toList();
      }
    } catch (e) {
      print("Lỗi tải giỏ hàng: $e");
    }
    return []; // Trả về rỗng nếu không có dữ liệu
  }

  // 3. Xóa giỏ hàng trên Firebase (Khi đặt hàng xong)
  Future<void> clearCart(String customerId) async {
    await _firestore.collection('carts').doc(customerId).delete();
  }
}