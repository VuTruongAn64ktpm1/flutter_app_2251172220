import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../repositories/cart_repository.dart';

class CartProvider with ChangeNotifier {
  List<OrderItem> _items = [];
  final CartRepository _cartRepo = CartRepository();
  String? _currentCustomerId; // Lưu ID người đang đăng nhập

  List<OrderItem> get items => _items;

  double get subtotal => _items.fold(0, (sum, item) => sum + (item.price * item.quantity));

  // 1. Hàm khởi tạo giỏ hàng khi user đăng nhập
  Future<void> loadCart(String customerId) async {
    _currentCustomerId = customerId;
    _items = await _cartRepo.getCart(customerId);
    notifyListeners();
  }

  // 2. Hàm thêm vào giỏ (Tự động lưu lên Firebase)
  void addToCart(ProductModel product, int quantity) {
    int index = _items.indexWhere((item) => item.productId == product.productId);
    if (index >= 0) {
      _items[index] = OrderItem(
        productId: product.productId,
        productName: product.name,
        quantity: _items[index].quantity + quantity,
        price: product.price,
      );
    } else {
      _items.add(OrderItem(
        productId: product.productId,
        productName: product.name,
        quantity: quantity,
        price: product.price,
      ));
    }
    notifyListeners();
    _syncToFirebase(); // <--- Lưu ngay
  }

  // 3. Hàm xóa item (Tự động lưu lên Firebase)
  void removeItem(String productId) {
    _items.removeWhere((item) => item.productId == productId);
    notifyListeners();
    _syncToFirebase(); // <--- Lưu ngay
  }

  // 4. Xóa sạch giỏ hàng (Khi đặt hàng xong hoặc Logout)
  void clearCart({bool deleteOnFirebase = true}) {
    _items.clear();
    notifyListeners();
    if (deleteOnFirebase) _syncToFirebase(isDelete: true);
  }

  // Hàm phụ trợ để đồng bộ
  void _syncToFirebase({bool isDelete = false}) {
    if (_currentCustomerId == null) return;
    if (isDelete) {
      _cartRepo.clearCart(_currentCustomerId!);
    } else {
      _cartRepo.updateCart(_currentCustomerId!, _items);
    }
  }
}