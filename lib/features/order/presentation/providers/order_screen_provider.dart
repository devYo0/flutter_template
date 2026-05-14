import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/router/route_names.dart';
import '../../../../shared/providers/base_screen_state.dart';
import '../../../../shared/providers/screen_effect.dart';
import '../../../../shared/providers/screen_notifier_mixin.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../../domain/providers/order_provider.dart';

part 'order_screen_provider.g.dart';

class OrderScreenState extends BaseScreenState {
  final OrderStatus? selectedStatus;
  final String? selectedOrderId;

  const OrderScreenState({
    super.effect,
    this.selectedStatus,
    this.selectedOrderId,
  });

  @override
  OrderScreenState copyWithEffect(ScreenEffect? effect) => OrderScreenState(
        effect: effect,
        selectedStatus: selectedStatus,
        selectedOrderId: selectedOrderId,
      );

  OrderScreenState copyWith({
    OrderStatus? selectedStatus,
    String? selectedOrderId,
  }) =>
      OrderScreenState(
        effect: effect,
        selectedStatus: selectedStatus ?? this.selectedStatus,
        selectedOrderId: selectedOrderId ?? this.selectedOrderId,
      );
}

@riverpod
class OrderScreenNotifier extends _$OrderScreenNotifier
    with ScreenNotifierMixin<OrderScreenState> {
  @override
  OrderScreenState build() => const OrderScreenState();

  void filterByStatus(OrderStatus? status) =>
      state = state.copyWith(selectedStatus: status, selectedOrderId: null);

  void selectOrder(String id) =>
      state = state.copyWith(selectedOrderId: id);

  Future<void> submitOrder(CreateOrderRequest request) async {
    emit(const StartAppLoading());
    try {
      final order = await ref
          .read(orderNotifierProvider.notifier)
          .createOrder(request);
      emit(const StopAppLoading());
      emit(const ShowSnackBar('สร้าง Order สำเร็จ'));
      emit(NavigateTo('${RouteNames.order}/${order.id}'));
    } catch (e) {
      emit(const StopAppLoading());
      emit(ShowSnackBar(e.toString(), isError: true));
    }
  }
}
