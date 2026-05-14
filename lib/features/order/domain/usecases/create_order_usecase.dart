import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/order.dart';
import '../repositories/order_repository.dart';
import '../../data/repositories/order_repository_impl.dart';

part 'create_order_usecase.g.dart';

class CreateOrderUsecase {
  final OrderRepository _repository;
  const CreateOrderUsecase(this._repository);

  Future<Order> call(CreateOrderRequest request) {
    return _repository.createOrder(request);
  }
}

@riverpod
CreateOrderUsecase createOrderUsecase(Ref ref) {
  return CreateOrderUsecase(ref.read(orderRepositoryProvider));
}
