import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/cart_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductModel product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            product.imageUrl.isNotEmpty
                ? Image.network(product.imageUrl, height: 300, width: double.infinity, fit: BoxFit.cover)
                : Container(height: 300, color: Colors.grey),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  Text("\$${product.price}", style: const TextStyle(fontSize: 20, color: Colors.red)),
                  const SizedBox(height: 10),
                  Text("Danh mục: ${product.category}", style: const TextStyle(color: Colors.grey)),
                  Text("Tồn kho: ${product.stock}", style: const TextStyle(color: Colors.blue)),
                  const SizedBox(height: 20),
                  const Text("Mô tả:", style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(product.description),
                  const SizedBox(height: 30),
                  
                  // Phần chọn số lượng
                  if (product.stock > 0) ...[
                    Row(
                      children: [
                        IconButton(
                          onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                          icon: const Icon(Icons.remove),
                        ),
                        Text(_quantity.toString(), style: const TextStyle(fontSize: 18)),
                        IconButton(
                          onPressed: _quantity < product.stock ? () => setState(() => _quantity++) : null,
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Provider.of<CartProvider>(context, listen: false).addToCart(product, _quantity);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã thêm vào giỏ hàng")));
                          Navigator.pop(context);
                        },
                        child: const Text("THÊM VÀO GIỎ HÀNG"),
                      ),
                    )
                  ] else 
                    const Center(child: Text("HẾT HÀNG", style: TextStyle(fontSize: 24, color: Colors.red, fontWeight: FontWeight.bold)))
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}