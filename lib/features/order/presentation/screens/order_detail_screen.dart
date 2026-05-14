import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../domain/entities/order.dart';
import '../providers/order_screen_provider.dart';
import '../../domain/providers/order_provider.dart';

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(orderNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Order Detail')),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (orders) {
          final order = orders.cast<Order?>().firstWhere(
                (o) => o!.id == orderId,
                orElse: () => null,
              );
          if (order == null) {
            return const Center(child: Text('Order not found'));
          }
          return _OrderDetailBody(order: order);
        },
      ),
    );
  }
}

class _OrderDetailBody extends StatelessWidget {
  final Order order;
  const _OrderDetailBody({required this.order});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Order #${order.id}',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text('Status: ${order.status.name.toUpperCase()}'),
        Text('Total: \$${order.totalAmount.toStringAsFixed(2)}'),
        if (order.note != null) ...[
          const SizedBox(height: 4),
          Text('Note: ${order.note}'),
        ],
        const Divider(height: 32),
        ...order.items.map(
          (item) => ListTile(
            title: Text(item.productName),
            subtitle: Text('x${item.quantity}'),
            trailing: Text(
              '\$${(item.unitPrice * item.quantity).toStringAsFixed(2)}',
            ),
          ),
        ),
      ],
    );
  }
}
