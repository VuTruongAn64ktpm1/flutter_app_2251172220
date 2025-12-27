import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/customer_model.dart';
import '../models/product_model.dart';
import '../repositories/product_repository.dart';
import '../providers/cart_provider.dart';
import 'product_detail_screen.dart';
import 'cart_screen.dart';
import 'order_history_screen.dart';

class HomeScreen extends StatefulWidget {
  final CustomerModel customer;
  const HomeScreen({super.key, required this.customer});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ProductRepository _productRepo = ProductRepository();
  String _searchQuery = "";
  String _selectedCategory = "All";
  final List<String> _categories = ["All", "Electronics", "Clothing", "Books"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Store App - 2251172220"), 
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrderHistoryScreen(customerId: widget.customer.customerId))),
          ),
          Consumer<CartProvider>(
            builder: (_, cart, __) => Badge(
              label: Text(cart.items.length.toString()),
              child: IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CartScreen(customer: widget.customer))),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter & Search
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(hintText: "Tìm kiếm...", prefixIcon: Icon(Icons.search)),
                    onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
                  ),
                ),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: _selectedCategory,
                  items: _categories.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (val) => setState(() => _selectedCategory = val!),
                )
              ],
            ),
          ),
          // Product List
          Expanded(
            child: StreamBuilder<List<ProductModel>>(
              stream: _selectedCategory == "All" 
                  ? _productRepo.getProducts() 
                  : _productRepo.getProductsByCategory(_selectedCategory),
              builder: (context, snapshot) {
                if (snapshot.hasError) return Center(child: Text("Lỗi: ${snapshot.error}"));
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                // Client-side search filtering
                final products = snapshot.data!.where((p) => p.name.toLowerCase().contains(_searchQuery)).toList();

                if (products.isEmpty) return const Center(child: Text("Không có sản phẩm"));

                return GridView.builder(
                  padding: const EdgeInsets.all(10),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.7),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: product.imageUrl.isNotEmpty 
                                ? Image.network(product.imageUrl, fit: BoxFit.cover, width: double.infinity)
                                : Container(color: Colors.grey),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1),
                                Text("\$${product.price}", style: const TextStyle(color: Colors.red)),
                                if (product.stock == 0) 
                                  const Text("HẾT HÀNG", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                                ElevatedButton(
                                  onPressed: product.stock > 0 
                                      ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)))
                                      : null, 
                                  child: const Text("Chi tiết"),
                                )
                              ],
                            ),
                          )
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}