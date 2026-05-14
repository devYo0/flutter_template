import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_template/features/order/domain/entities/order.dart';
import 'package:flutter_template/features/order/domain/repositories/order_repository.dart';
import 'package:flutter_template/features/order/data/repositories/order_repository_impl.dart';
import 'package:flutter_template/features/order/presentation/providers/order_screen_provider.dart';
import 'package:flutter_template/shared/providers/screen_effect.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockOrderRepository extends Mock implements OrderRepository {}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

final _fakeOrder = Order(
  id: 'order_1',
  userId: 'user_1',
  items: const [],
  totalAmount: 100,
  status: OrderStatus.pending,
  createdAt: DateTime(2026, 1, 1),
);

final _fakeRequest = CreateOrderRequest(
  items: [OrderItemRequest(productId: 'p1', quantity: 1)],
);

ProviderContainer _makeContainer(MockOrderRepository mockRepo) {
  return ProviderContainer(
    overrides: [
      orderRepositoryProvider.overrideWithValue(mockRepo),
    ],
  );
}

List<ScreenEffect> _collectEffects(ProviderContainer container) {
  final effects = <ScreenEffect>[];
  container.listen(
    orderScreenNotifierProvider.select((s) => s.effect),
    (_, effect) {
      if (effect != null) effects.add(effect);
    },
    fireImmediately: false,
  );
  return effects;
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  late MockOrderRepository mockRepo;
  late ProviderContainer container;

  setUp(() => mockRepo = MockOrderRepository());
  tearDown(() => container.dispose());

  group('submitOrder — สำเร็จ', () {
    setUp(() {
      when(() => mockRepo.getOrders(status: null))
          .thenAnswer((_) async => []);
      when(() => mockRepo.createOrder(_fakeRequest))
          .thenAnswer((_) async => _fakeOrder);
      container = _makeContainer(mockRepo);
    });

    test('emit StartAppLoading → StopAppLoading → ShowSnackBar → NavigateTo', () async {
      final effects = _collectEffects(container);

      await container
          .read(orderScreenNotifierProvider.notifier)
          .submitOrder(_fakeRequest);

      expect(effects, [
        isA<StartAppLoading>(),
        isA<StopAppLoading>(),
        isA<ShowSnackBar>().having((e) => e.isError, 'isError', false),
        isA<NavigateTo>().having((e) => e.route, 'route', contains(_fakeOrder.id)),
      ]);
    });

    test('ไม่มี ShowSnackBar error', () async {
      final effects = _collectEffects(container);

      await container
          .read(orderScreenNotifierProvider.notifier)
          .submitOrder(_fakeRequest);

      expect(effects.whereType<ShowSnackBar>().where((e) => e.isError), isEmpty);
    });

    test('เรียก createOrder ครั้งเดียว', () async {
      await container
          .read(orderScreenNotifierProvider.notifier)
          .submitOrder(_fakeRequest);

      verify(() => mockRepo.createOrder(_fakeRequest)).called(1);
    });
  });

  group('submitOrder — ไม่สำเร็จ', () {
    setUp(() {
      when(() => mockRepo.getOrders(status: null))
          .thenAnswer((_) async => []);
      when(() => mockRepo.createOrder(_fakeRequest))
          .thenThrow(Exception('Server error'));
      container = _makeContainer(mockRepo);
    });

    test('emit StartAppLoading → StopAppLoading → ShowSnackBar error', () async {
      final effects = _collectEffects(container);

      await container
          .read(orderScreenNotifierProvider.notifier)
          .submitOrder(_fakeRequest);

      expect(effects, [
        isA<StartAppLoading>(),
        isA<StopAppLoading>(),
        isA<ShowSnackBar>().having((e) => e.isError, 'isError', true),
      ]);
    });

    test('ไม่มี NavigateTo', () async {
      final effects = _collectEffects(container);

      await container
          .read(orderScreenNotifierProvider.notifier)
          .submitOrder(_fakeRequest);

      expect(effects.whereType<NavigateTo>(), isEmpty);
    });

    test('snackbar message มี error text', () async {
      final effects = _collectEffects(container);

      await container
          .read(orderScreenNotifierProvider.notifier)
          .submitOrder(_fakeRequest);

      final snackBar = effects.whereType<ShowSnackBar>().first;
      expect(snackBar.message, contains('Server error'));
    });
  });

  group('filter', () {
    setUp(() {
      when(() => mockRepo.getOrders(status: null))
          .thenAnswer((_) async => []);
      container = _makeContainer(mockRepo);
    });

    test('filterByStatus เปลี่ยน selectedStatus', () {
      container
          .read(orderScreenNotifierProvider.notifier)
          .filterByStatus(OrderStatus.pending);

      expect(
        container.read(orderScreenNotifierProvider).selectedStatus,
        OrderStatus.pending,
      );
    });

    test('filterByStatus null reset selectedStatus', () {
      container
          .read(orderScreenNotifierProvider.notifier)
          .filterByStatus(null);

      expect(
        container.read(orderScreenNotifierProvider).selectedStatus,
        isNull,
      );
    });
  });
}
