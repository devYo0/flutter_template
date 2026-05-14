import 'package:flutter/material.dart';
import '../../domain/entities/order.dart';

class OrderCard extends StatelessWidget {
  final Order order;
  final bool isSelected;
  final VoidCallback? onTap;

  const OrderCard({
    super.key,
    required this.order,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: isSelected ? scheme.primaryContainer : null,
      child: ListTile(
        onTap: onTap,
        title: Text('Order #${order.id}'),
        subtitle: Text('${order.items.length} items · \$${order.totalAmount.toStringAsFixed(2)}'),
        trailing: _StatusBadge(status: order.status),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final OrderStatus status;
  const _StatusBadge({required this.status});

  static const _colors = {
    OrderStatus.pending: Colors.orange,
    OrderStatus.processing: Colors.blue,
    OrderStatus.shipped: Colors.purple,
    OrderStatus.delivered: Colors.green,
    OrderStatus.cancelled: Colors.red,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (_colors[status] ?? Colors.grey).withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: _colors[status] ?? Colors.grey,
        ),
      ),
    );
  }
}
