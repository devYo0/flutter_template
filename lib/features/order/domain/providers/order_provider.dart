import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/order_repository_impl.dart';
import '../entities/order.dart';
import '../repositories/order_repository.dart';

part 'order_provider.g.dart';

@riverpod
class OrderNotifier extends _$OrderNotifier {
  @override
  Future<List<Order>> build() {
    return ref.read(orderRepositoryProvider).getOrders();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<Order> createOrder(CreateOrderRequest request) async {
    final order = await ref.read(orderRepositoryProvider).createOrder(request);
    ref.invalidateSelf();
    return order;
  }
}
