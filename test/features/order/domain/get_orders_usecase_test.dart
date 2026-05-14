import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_template/features/order/domain/entities/order.dart';
import 'package:flutter_template/features/order/domain/repositories/order_repository.dart';
import 'package:flutter_template/features/order/domain/usecases/get_orders_usecase.dart';

class MockOrderRepository extends Mock implements OrderRepository {}

void main() {
  late MockOrderRepository mockRepo;
  late GetOrdersUsecase usecase;

  final tOrders = [
    Order(
      id: '1',
      userId: 'user_1',
      items: const [],
      totalAmount: 100,
      status: OrderStatus.pending,
      createdAt: DateTime(2026, 1, 1),
    ),
  ];

  setUp(() {
    mockRepo = MockOrderRepository();
    usecase = GetOrdersUsecase(mockRepo);
  });

  test('return orders from repository', () async {
    when(() => mockRepo.getOrders(status: null))
        .thenAnswer((_) async => tOrders);

    final result = await usecase.call();

    expect(result, tOrders);
    verify(() => mockRepo.getOrders(status: null)).called(1);
    verifyNoMoreInteractions(mockRepo);
  });

  test('filter orders by status', () async {
    when(() => mockRepo.getOrders(status: OrderStatus.pending))
        .thenAnswer((_) async => tOrders);

    final result = await usecase.call(status: OrderStatus.pending);

    expect(result, tOrders);
    verify(() => mockRepo.getOrders(status: OrderStatus.pending)).called(1);
  });
}
