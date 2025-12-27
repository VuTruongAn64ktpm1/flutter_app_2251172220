import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';

class OrderRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Tạo đơn hàng với Transaction
  Future<void> createOrder(OrderModel order) async {
    await _firestore.runTransaction((transaction) async {
      // 1. Kiểm tra tồn kho cho TẤT CẢ sản phẩm trước
      for (var item in order.items) {
        DocumentReference productRef = _firestore.collection('products').doc(item.productId);
        DocumentSnapshot productSnapshot = await transaction.get(productRef);

        if (!productSnapshot.exists) {
          throw Exception("Sản phẩm ${item.productName} không tồn tại!");
        }

        int currentStock = productSnapshot.get('stock');
        if (currentStock < item.quantity) {
          throw Exception("Sản phẩm ${item.productName} không đủ số lượng tồn kho!");
        }

        // 2. Giảm tồn kho
        transaction.update(productRef, {'stock': currentStock - item.quantity});
      }

      // 3. Tạo đơn hàng
      DocumentReference orderRef = _firestore.collection('orders').doc(); // Auto ID
      transaction.set(orderRef, order.toMap());
    });
  }

  // Lấy đơn hàng của user
  Stream<List<OrderModel>> getOrdersByCustomer(String customerId) {
    return _firestore
        .collection('orders')
        .where('customerId', isEqualTo: customerId)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => OrderModel.fromDocument(doc)).toList());
  }

  // Hủy đơn hàng và hoàn kho
  Future<void> cancelOrder(String orderId) async {
    await _firestore.runTransaction((transaction) async {
      DocumentReference orderRef = _firestore.collection('orders').doc(orderId);
      DocumentSnapshot orderSnap = await transaction.get(orderRef);
      
      if (!orderSnap.exists) throw Exception("Đơn hàng không tồn tại");
      
      String status = orderSnap.get('status');
      if (status != 'pending') throw Exception("Chỉ hủy được đơn hàng đang chờ (Pending)");

      // Lấy danh sách items để cộng lại kho
      List<dynamic> itemsData = orderSnap.get('items');
      
      for (var itemData in itemsData) {
        String productId = itemData['productId'];
        int qty = itemData['quantity'];
        
        DocumentReference productRef = _firestore.collection('products').doc(productId);
        // Đọc stock hiện tại (phải đọc trong transaction để update an toàn)
        DocumentSnapshot productSnap = await transaction.get(productRef);
        if (productSnap.exists) {
           int currentStock = productSnap.get('stock');
           transaction.update(productRef, {'stock': currentStock + qty});
        }
      }

      // Cập nhật trạng thái đơn hàng
      transaction.update(orderRef, {'status': 'cancelled'});
    });
  }
}