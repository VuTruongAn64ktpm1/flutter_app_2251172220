import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../models/customer_model.dart';
import '../models/order_model.dart';
import '../repositories/order_repository.dart';

class CartScreen extends StatelessWidget {
  final CustomerModel customer;
  const CartScreen({super.key, required this.customer});

  void _placeOrder(BuildContext context, CartProvider cart) async {
    if (cart.items.isEmpty) return;

    final shippingFee = 30000.0;
    final subtotal = cart.subtotal;
    final total = subtotal + shippingFee;

    // Show dialog confirm address
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Xác nhận đặt hàng"),
        content: Text("Gửi đến: ${customer.address}\nTổng tiền: $total"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Hủy")),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Đặt hàng")),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final order = OrderModel(
          orderId: '', // Firebase tự tạo ID nếu set doc() rỗng
          customerId: customer.customerId,
          items: cart.items,
          subtotal: subtotal,
          shippingFee: shippingFee,
          total: total,
          orderDate: DateTime.now(),
          shippingAddress: customer.address,
          status: 'pending',
          paymentMethod: 'cod',
        );

        await OrderRepository().createOrder(order);
        cart.clearCart();
        
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đặt hàng thành công!")));
          Navigator.pop(context);
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Giỏ hàng")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: cart.items.length,
              itemBuilder: (context, index) {
                final item = cart.items[index];
                return ListTile(
                  title: Text(item.productName),
                  subtitle: Text("${item.quantity} x ${item.price}"),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => cart.removeItem(item.productId),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text("Tổng cộng:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text("\$${cart.subtotal}", style: const TextStyle(fontSize: 18, color: Colors.green)),
                ]),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: cart.items.isEmpty ? null : () => _placeOrder(context, cart),
                    child: const Text("ĐẶT HÀNG NGAY"),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}