import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/order.dart';
import '../repositories/order_repository.dart';
import '../../data/repositories/order_repository_impl.dart';

part 'get_orders_usecase.g.dart';

class GetOrdersUsecase {
  final OrderRepository _repository;
  const GetOrdersUsecase(this._repository);

  Future<List<Order>> call({OrderStatus? status}) {
    return _repository.getOrders(status: status);
  }
}

@riverpod
GetOrdersUsecase getOrdersUsecase(Ref ref) {
  return GetOrdersUsecase(ref.read(orderRepositoryProvider));
}
