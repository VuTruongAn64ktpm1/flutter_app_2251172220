import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/customer_model.dart';
import 'package:uuid/uuid.dart';

class AuthRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Đăng ký và lưu thông tin Customer
  Future<void> registerCustomer(CustomerModel customer) async {
    await _firestore.collection('customers').doc(customer.customerId).set(customer.toMap());
  }

  // Đăng nhập (Simulation đơn giản: Check email tồn tại)
  Future<CustomerModel?> login(String email) async {
    final snapshot = await _firestore.collection('customers').where('email', isEqualTo: email).limit(1).get();
    if (snapshot.docs.isNotEmpty) {
      final customer = CustomerModel.fromMap(snapshot.docs.first.data(), snapshot.docs.first.id);
      // Lưu vào SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('customerId', customer.customerId);
      await prefs.setString('fullName', customer.fullName);
      return customer;
    }
    return null;
  }
  
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}