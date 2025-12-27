import 'package:cloud_firestore/cloud_firestore.dart';

class DataSeeder {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Danh mục theo đề bài
  final List<String> categories = ["Electronics", "Clothing", "Food", "Books", "Toys"];

  Future<void> seedData() async {
    // 1. Tạo 5 Customers mẫu
    await _seedCustomers();
    
    // 2. Tạo 15 Products mẫu
    await _seedProducts();
    
    print("✅ Đã nạp xong dữ liệu mẫu!");
  }

  Future<void> _seedCustomers() async {
    // Kiểm tra sơ bộ để tránh spam dữ liệu nếu đã có rồi (tuỳ chọn)
    // Ở đây mình cứ add thẳng theo yêu cầu đề
    
    List<Map<String, dynamic>> customers = [
      {
        'email': 'student@hcmute.edu.vn',
        'fullName': 'Nguyễn Văn Sinh Viên',
        'phoneNumber': '0909000001',
        'address': '01 Võ Văn Ngân',
        'city': 'Thủ Đức',
        'postalCode': '70000',
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'email': 'khachhang1@gmail.com',
        'fullName': 'Trần Thị Khách',
        'phoneNumber': '0909000002',
        'address': '123 Lê Lợi',
        'city': 'Hồ Chí Minh',
        'postalCode': '70000',
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'email': 'khachhang2@test.com',
        'fullName': 'Lê Văn Test',
        'phoneNumber': '0909000003',
        'address': '456 Nguyễn Huệ',
        'city': 'Hồ Chí Minh',
        'postalCode': '70000',
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
       {
        'email': 'khachhang3@demo.com',
        'fullName': 'Phạm Demo',
        'phoneNumber': '0909000004',
        'address': '789 Điện Biên Phủ',
        'city': 'Đà Nẵng',
        'postalCode': '50000',
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
       {
        'email': 'khachhang4@sample.com',
        'fullName': 'Hoàng Sample',
        'phoneNumber': '0909000005',
        'address': '101 Hai Bà Trưng',
        'city': 'Hà Nội',
        'postalCode': '10000',
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
    ];

    for (var cus in customers) {
      // Dùng add để Firebase tự sinh ID ngẫu nhiên
      await _firestore.collection('customers').add(cus);
    }
  }

  Future<void> _seedProducts() async {
    for (int i = 1; i <= 15; i++) {
      // Chia đều category: Electronics, Clothing, Food... xoay vòng
      String category = categories[(i - 1) % categories.length];
      
      await _firestore.collection('products').add({
        'name': 'Sản phẩm Demo $i ($category)',
        'description': 'Mô tả chi tiết cho sản phẩm số $i thuộc loại $category. Sản phẩm chất lượng cao.',
        'price': (i * 150000).toDouble(), // Giá tăng dần
        'category': category,
        'brand': 'Brand ${(i % 3) + 1}', // Giả lập 3 brand: Brand 1, Brand 2, Brand 3
        'stock': 20, // Số lượng tồn kho ban đầu
        'imageUrl': 'https://placehold.co/400x400?text=Product+$i', // Ảnh placeholder có số
        'rating': 4.0 + (i % 10) / 10, // Random rating 4.0 -> 4.9
        'reviewCount': i * 5,
        'isAvailable': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }
}