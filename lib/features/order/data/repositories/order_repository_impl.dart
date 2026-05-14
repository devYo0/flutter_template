import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_remote_datasource.dart';
import '../models/order_model.dart';

part 'order_repository_impl.g.dart';

@riverpod
OrderRepository orderRepository(Ref ref) {
  return OrderRepositoryImpl(ref.read(orderRemoteDataSourceProvider));
}

class OrderRepositoryImpl implements OrderRepository {
  final OrderRemoteDataSource _remote;
  const OrderRepositoryImpl(this._remote);

  @override
  Future<List<Order>> getOrders({OrderStatus? status}) async {
    try {
      final models = await _remote.getOrders(status: status?.name);
      return models.map((m) => m.toEntity()).toList();
    } on ServerException catch (e) {
      throw Failure.server(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw Failure.network(message: e.message);
    }
  }

  @override
  Future<Order> getOrderById(String id) async {
    try {
      final model = await _remote.getOrderById(id);
      return model.toEntity();
    } on ServerException catch (e) {
      throw Failure.server(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw Failure.network(message: e.message);
    }
  }

  @override
  Future<Order> createOrder(CreateOrderRequest request) async {
    try {
      final body = {
        'items': request.items
            .map((i) => {'product_id': i.productId, 'quantity': i.quantity})
            .toList(),
        if (request.note != null) 'note': request.note,
      };
      final model = await _remote.createOrder(body);
      return model.toEntity();
    } on ServerException catch (e) {
      throw Failure.server(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw Failure.network(message: e.message);
    }
  }

  @override
  Future<void> cancelOrder(String id) async {
    try {
      await _remote.cancelOrder(id);
    } on ServerException catch (e) {
      throw Failure.server(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw Failure.network(message: e.message);
    }
  }
}
