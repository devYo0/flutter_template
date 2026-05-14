import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_template/features/order/domain/entities/order.dart';
import 'package:flutter_template/features/order/domain/repositories/order_repository.dart';
import 'package:flutter_template/features/order/data/repositories/order_repository_impl.dart';
import 'package:flutter_template/features/order/domain/providers/order_provider.dart';

class MockOrderRepository extends Mock implements OrderRepository {}

void main() {
  late MockOrderRepository mockRepo;
  late ProviderContainer container;

  final tOrders = [
    Order(
      id: 'order_1',
      userId: 'user_1',
      items: const [],
      totalAmount: 100,
      status: OrderStatus.pending,
      createdAt: DateTime(2026, 1, 1),
    ),
  ];

  setUp(() {
    mockRepo = MockOrderRepository();
    container = ProviderContainer(
      overrides: [
        orderRepositoryProvider.overrideWithValue(mockRepo),
      ],
    );
  });

  tearDown(() => container.dispose());

  test('OrderNotifier loads orders on build', () async {
    when(() => mockRepo.getOrders(status: null))
        .thenAnswer((_) async => tOrders);

    final result = await container.read(orderNotifierProvider.future);

    expect(result, tOrders);
  });

  test('OrderNotifier refresh reloads orders', () async {
    when(() => mockRepo.getOrders(status: null))
        .thenAnswer((_) async => tOrders);

    await container.read(orderNotifierProvider.future);
    await container.read(orderNotifierProvider.notifier).refresh();

    verify(() => mockRepo.getOrders(status: null)).called(2);
  });
}
