import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../models/order_model.dart';

part 'order_remote_datasource.g.dart';

abstract interface class OrderRemoteDataSource {
  Future<List<OrderModel>> getOrders({String? status});
  Future<OrderModel> getOrderById(String id);
  Future<OrderModel> createOrder(Map<String, dynamic> body);
  Future<void> cancelOrder(String id);
}

// สลับระหว่าง mock กับ real ที่นี่จุดเดียว
@riverpod
OrderRemoteDataSource orderRemoteDataSource(Ref ref) {
  return OrderMockDataSource();
  // TODO: เปลี่ยนเป็น real เมื่อมี API จริง
  // return OrderRemoteDataSourceImpl(ref.read(apiClientProvider));
}

// ---------------------------------------------------------------------------
// Mock — ใช้ตอน dev / ยังไม่มี API
// ---------------------------------------------------------------------------

class OrderMockDataSource implements OrderRemoteDataSource {
  static final _orders = [
    OrderModel(
      id: 'ORD-001',
      userId: 'user_1',
      items: const [
        OrderItemModel(
          productId: 'p1',
          productName: 'iPhone Case',
          quantity: 2,
          unitPrice: 299.0,
        ),
        OrderItemModel(
          productId: 'p2',
          productName: 'Screen Protector',
          quantity: 1,
          unitPrice: 99.0,
        ),
      ],
      totalAmount: 697.0,
      status: 'pending',
      createdAt: '2026-05-01T10:00:00.000Z',
      note: 'Please pack carefully',
    ),
    OrderModel(
      id: 'ORD-002',
      userId: 'user_1',
      items: const [
        OrderItemModel(
          productId: 'p3',
          productName: 'USB-C Cable',
          quantity: 3,
          unitPrice: 199.0,
        ),
      ],
      totalAmount: 597.0,
      status: 'processing',
      createdAt: '2026-05-05T14:30:00.000Z',
    ),
    OrderModel(
      id: 'ORD-003',
      userId: 'user_1',
      items: const [
        OrderItemModel(
          productId: 'p4',
          productName: 'Wireless Charger',
          quantity: 1,
          unitPrice: 890.0,
        ),
      ],
      totalAmount: 890.0,
      status: 'delivered',
      createdAt: '2026-04-20T09:00:00.000Z',
    ),
    OrderModel(
      id: 'ORD-004',
      userId: 'user_1',
      items: const [
        OrderItemModel(
          productId: 'p5',
          productName: 'AirPods Case',
          quantity: 1,
          unitPrice: 450.0,
        ),
      ],
      totalAmount: 450.0,
      status: 'cancelled',
      createdAt: '2026-04-15T11:00:00.000Z',
    ),
  ];

  @override
  Future<List<OrderModel>> getOrders({String? status}) async {
    await _fakeDelay();
    if (status == null) return List.from(_orders);
    return _orders.where((o) => o.status == status).toList();
  }

  @override
  Future<OrderModel> getOrderById(String id) async {
    await _fakeDelay();
    return _orders.firstWhere(
      (o) => o.id == id,
      orElse: () => throw Exception('Order $id not found'),
    );
  }

  @override
  Future<OrderModel> createOrder(Map<String, dynamic> body) async {
    await _fakeDelay();
    final newOrder = OrderModel(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch}',
      userId: 'user_1',
      items: (body['items'] as List)
          .map((i) => OrderItemModel(
                productId: i['product_id'] as String,
                productName: 'Product ${i['product_id']}',
                quantity: i['quantity'] as int,
                unitPrice: 100.0,
              ))
          .toList(),
      totalAmount: (body['items'] as List).fold(
        0.0,
        (sum, i) => sum + (i['quantity'] as int) * 100.0,
      ),
      status: 'pending',
      createdAt: DateTime.now().toIso8601String(),
      note: body['note'] as String?,
    );
    _orders.add(newOrder);
    return newOrder;
  }

  @override
  Future<void> cancelOrder(String id) async {
    await _fakeDelay();
    final index = _orders.indexWhere((o) => o.id == id);
    if (index == -1) throw Exception('Order $id not found');
    _orders[index] = OrderModel(
      id: _orders[index].id,
      userId: _orders[index].userId,
      items: _orders[index].items,
      totalAmount: _orders[index].totalAmount,
      status: 'cancelled',
      createdAt: _orders[index].createdAt,
      note: _orders[index].note,
    );
  }

  Future<void> _fakeDelay() => Future.delayed(const Duration(milliseconds: 800));
}

// ---------------------------------------------------------------------------
// Real — ใช้ตอนมี API จริง
// ---------------------------------------------------------------------------

class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  final ApiClient _client;
  const OrderRemoteDataSourceImpl(this._client);

  @override
  Future<List<OrderModel>> getOrders({String? status}) {
    return _client.get(
      '/orders',
      queryParameters: status != null ? {'status': status} : null,
      fromJson: (data) => (data['data'] as List)
          .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  Future<OrderModel> getOrderById(String id) {
    return _client.get(
      '/orders/$id',
      fromJson: (data) => OrderModel.fromJson(data['data']),
    );
  }

  @override
  Future<OrderModel> createOrder(Map<String, dynamic> body) {
    return _client.post(
      '/orders',
      data: body,
      fromJson: (data) => OrderModel.fromJson(data['data']),
    );
  }

  @override
  Future<void> cancelOrder(String id) {
    return _client.delete('/orders/$id');
  }
}
