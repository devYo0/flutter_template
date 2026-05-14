import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/order.dart';

part 'order_model.freezed.dart';
part 'order_model.g.dart';

@freezed
class OrderModel with _$OrderModel {
  const factory OrderModel({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    required List<OrderItemModel> items,
    @JsonKey(name: 'total_amount') required double totalAmount,
    required String status,
    @JsonKey(name: 'created_at') required String createdAt,
    String? note,
  }) = _OrderModel;

  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      _$OrderModelFromJson(json);
}

@freezed
class OrderItemModel with _$OrderItemModel {
  const factory OrderItemModel({
    @JsonKey(name: 'product_id') required String productId,
    @JsonKey(name: 'product_name') required String productName,
    required int quantity,
    @JsonKey(name: 'unit_price') required double unitPrice,
  }) = _OrderItemModel;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) =>
      _$OrderItemModelFromJson(json);
}

extension OrderModelX on OrderModel {
  Order toEntity() => Order(
        id: id,
        userId: userId,
        items: items.map((i) => i.toEntity()).toList(),
        totalAmount: totalAmount,
        status: _parseStatus(status),
        createdAt: DateTime.parse(createdAt),
        note: note,
      );

  static OrderStatus _parseStatus(String s) =>
      OrderStatus.values.firstWhere((e) => e.name == s,
          orElse: () => OrderStatus.pending);
}

extension OrderItemModelX on OrderItemModel {
  OrderItem toEntity() => OrderItem(
        productId: productId,
        productName: productName,
        quantity: quantity,
        unitPrice: unitPrice,
      );
}
