import 'package:freezed_annotation/freezed_annotation.dart';

part 'order.freezed.dart';

enum OrderStatus { pending, processing, shipped, delivered, cancelled }

@freezed
class Order with _$Order {
  const factory Order({
    required String id,
    required String userId,
    required List<OrderItem> items,
    required double totalAmount,
    required OrderStatus status,
    required DateTime createdAt,
    String? note,
  }) = _Order;
}

@freezed
class OrderItem with _$OrderItem {
  const factory OrderItem({
    required String productId,
    required String productName,
    required int quantity,
    required double unitPrice,
  }) = _OrderItem;
}
