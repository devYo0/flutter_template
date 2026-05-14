import '../entities/order.dart';

abstract interface class OrderRepository {
  Future<List<Order>> getOrders({OrderStatus? status});
  Future<Order> getOrderById(String id);
  Future<Order> createOrder(CreateOrderRequest request);
  Future<void> cancelOrder(String id);
}










class CreateOrderRequest {
  final List<OrderItemRequest> items;
  final String? note;
  const CreateOrderRequest({required this.items, this.note});
}

class OrderItemRequest {
  final String productId;
  final int quantity;
  const OrderItemRequest({required this.productId, required this.quantity});
}
