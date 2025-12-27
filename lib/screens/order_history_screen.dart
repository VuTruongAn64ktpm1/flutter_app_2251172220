import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Cần thêm package intl vào pubspec.yaml nếu chưa có
import '../repositories/order_repository.dart';
import '../models/order_model.dart';

class OrderHistoryScreen extends StatelessWidget {
  final String customerId;
  const OrderHistoryScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context) {
    final OrderRepository orderRepo = OrderRepository();

    return Scaffold(
      appBar: AppBar(title: const Text("Lịch sử đơn hàng")),
      body: StreamBuilder<List<OrderModel>>(
        stream: orderRepo.getOrdersByCustomer(customerId),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text("Lỗi: ${snapshot.error}"));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final orders = snapshot.data!;
          if (orders.isEmpty) return const Center(child: Text("Chưa có đơn hàng nào"));

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              Color statusColor = Colors.grey;
              if (order.status == 'pending') statusColor = Colors.orange;
              if (order.status == 'cancelled') statusColor = Colors.red;
              if (order.status == 'delivered') statusColor = Colors.green;

              return Card(
                margin: const EdgeInsets.all(8),
                child: ExpansionTile(
                  title: Text("Đơn hàng: ...${order.orderId.substring(order.orderId.length - 5)}"),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Ngày: ${DateFormat('dd/MM/yyyy HH:mm').format(order.orderDate)}"),
                      Text("Tổng tiền: \$${order.total}", style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(order.status.toUpperCase(), style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  children: [
                    ...order.items.map((item) => ListTile(
                      title: Text(item.productName),
                      trailing: Text("${item.quantity} x \$${item.price}"),
                    )),
                    if (order.status == 'pending')
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                          onPressed: () async {
                             try {
                               await orderRepo.cancelOrder(order.orderId);
                               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã hủy đơn hàng")));
                             } catch (e) {
                               ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
                             }
                          },
                          child: const Text("Hủy Đơn Hàng", style: TextStyle(color: Colors.white)),
                        ),
                      )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}