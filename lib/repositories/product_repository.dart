import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ProductRepository {
  final CollectionReference _productsRef = FirebaseFirestore.instance.collection('products');

  // Lấy tất cả (Stream để Realtime)
  Stream<List<ProductModel>> getProducts() {
    return _productsRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => ProductModel.fromDocument(doc)).toList();
    });
  }

  // Lấy theo Category
  Stream<List<ProductModel>> getProductsByCategory(String category) {
    return _productsRef.where('category', isEqualTo: category).snapshots().map((snapshot) {
       return snapshot.docs.map((doc) => ProductModel.fromDocument(doc)).toList();
    });
  }
}