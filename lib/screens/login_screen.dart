import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart'; // <--- Mới thêm
import '../repositories/auth_repository.dart';
import '../models/customer_model.dart';
import '../providers/cart_provider.dart'; // <--- Mới thêm
import 'home_screen.dart';
import 'register_screen.dart'; 
import '../services/seeder.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final AuthRepository _authRepo = AuthRepository();
  bool _isLoading = false;

  // Hàm xử lý đăng nhập
  void _login() async {
    if (_emailController.text.isEmpty) return;

    setState(() => _isLoading = true);

    // 1. Gọi Firebase kiểm tra đăng nhập
    final customer = await _authRepo.login(_emailController.text.trim());

    if (customer != null && mounted) {
      // 2. --- [MỚI] TẢI GIỎ HÀNG TỪ FIREBASE VỀ ---
      // Dùng await để đảm bảo tải xong mới vào màn hình chính
      try {
        await Provider.of<CartProvider>(context, listen: false).loadCart(customer.customerId);
      } catch (e) {
        print("Lỗi tải giỏ hàng: $e"); // Log lỗi nếu có, nhưng vẫn cho đăng nhập
      }
      // --------------------------------------------

      setState(() => _isLoading = false); // Tắt loading

      // 3. Chuyển màn hình
      if (mounted) {
        Navigator.pushReplacement(
          context, 
          MaterialPageRoute(builder: (_) => HomeScreen(customer: customer))
        );
      }
    } else {
      // Đăng nhập thất bại
      setState(() => _isLoading = false); 
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email không tồn tại!'))
        );
      }
    }
  }

  // Hàm nạp dữ liệu mẫu
  void _runSeeder() async {
    setState(() => _isLoading = true);
    try {
      await DataSeeder().seedData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Đã thêm 5 User và 15 Product mẫu!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  } 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login - 2251172220")), // Yêu cầu bắt buộc
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _emailController, 
              decoration: const InputDecoration(labelText: 'Email')
            ),
            const SizedBox(height: 20),
            
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _login, 
                    child: const Text("Đăng nhập")
                  ),
            
            TextButton(
              onPressed: () => Navigator.push(
                context, 
                MaterialPageRoute(builder: (_) => const RegisterScreen())
              ),
              child: const Text("Chưa có tài khoản? Đăng ký ngay"),
            ),
            
            const SizedBox(height: 50),
            const Divider(),
            
            // NÚT ĐỂ NẠP DỮ LIỆU
            TextButton.icon(
              onPressed: _isLoading ? null : _runSeeder,
              icon: const Icon(Icons.cloud_upload, color: Colors.orange),
              label: const Text("Nạp Dữ Liệu Mẫu (Chạy 1 lần thôi)",
                  style: TextStyle(color: Colors.orange)),
            )
          ],
        ),
      ),
    );
  }
}