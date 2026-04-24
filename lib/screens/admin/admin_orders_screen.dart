import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../../models/order_model.dart';

class AdminOrdersScreen extends ConsumerWidget {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(allOrdersStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('All Orders')),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (orders) {
          if (orders.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined,
                      size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No orders yet',
                      style: TextStyle(fontSize: 18, color: Colors.grey)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (_, i) => _AdminOrderCard(order: orders[i]),
          );
        },
      ),
    );
  }
}

class _AdminOrderCard extends ConsumerWidget {
  final OrderModel order;
  const _AdminOrderCard({required this.order});

  Color _statusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'shipped':
        return Colors.purple;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(order.productName,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ),
                _StatusDropdown(order: order),
              ],
            ),
            const SizedBox(height: 8),
            Text('Customer: ${order.userName}',
                style: TextStyle(color: Colors.grey.shade600)),
            Text('Color: ${order.selectedColor} · Size: ${order.selectedSize}',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
            Text('Address: ${order.deliveryAddress}',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('\$${order.totalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.green)),
                Text(
                  '${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year}',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusDropdown extends ConsumerWidget {
  final OrderModel order;
  const _StatusDropdown({required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const statuses = [
      'pending',
      'processing',
      'shipped',
      'delivered',
      'cancelled'
    ];

    Color statusColor(String s) {
      switch (s) {
        case 'pending':
          return Colors.orange;
        case 'processing':
          return Colors.blue;
        case 'shipped':
          return Colors.purple;
        case 'delivered':
          return Colors.green;
        case 'cancelled':
          return Colors.red;
        default:
          return Colors.grey;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: statusColor(order.status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
            color: statusColor(order.status).withOpacity(0.5)),
      ),
      child: DropdownButton<String>(
        value: order.status,
        isDense: true,
        underline: const SizedBox.shrink(),
        style: TextStyle(
            color: statusColor(order.status),
            fontWeight: FontWeight.bold,
            fontSize: 12),
        items: statuses
            .map((s) => DropdownMenuItem(
                value: s, child: Text(s.toUpperCase())))
            .toList(),
        onChanged: (newStatus) async {
          if (newStatus == null || newStatus == order.status) return;
          await ref
              .read(orderServiceProvider)
              .updateOrderStatus(order.id, newStatus);
        },
      ),
    );
  }
}
