import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/route_names.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/screen_effect_mixin.dart';
import '../providers/order_screen_provider.dart';
import '../../domain/providers/order_provider.dart';
import '../widgets/order_card.dart';
import '../widgets/order_status_filter.dart';

class OrderScreen extends ConsumerWidget {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    listenEffect(context, ref, orderScreenNotifierProvider.select((s) => s.effect));

    final ordersAsync = ref.watch(orderNotifierProvider);
    final screen = ref.watch(orderScreenNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.goNamed(RouteNames.createOrder),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          OrderStatusFilter(
            selected: screen.selectedStatus,
            onChanged: ref
                .read(orderScreenNotifierProvider.notifier)
                .filterByStatus,
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: ref.read(orderNotifierProvider.notifier).refresh,
              child: ordersAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => ErrorView(
                  message: e.toString(),
                  onRetry: ref.read(orderNotifierProvider.notifier).refresh,
                ),
                data: (orders) {
                  final filtered = screen.selectedStatus == null
                      ? orders
                      : orders
                          .where((o) => o.status == screen.selectedStatus)
                          .toList();

                  if (filtered.isEmpty) {
                    return const Center(child: Text('No orders found'));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) => OrderCard(
                      order: filtered[i],
                      isSelected: screen.selectedOrderId == filtered[i].id,
                      onTap: () {
                        ref
                            .read(orderScreenNotifierProvider.notifier)
                            .selectOrder(filtered[i].id);
                        context.goNamed(
                          RouteNames.orderDetail,
                          pathParameters: {'orderId': filtered[i].id},
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
