import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/order/presentation/screens/order_screen.dart';
import '../../features/order/presentation/screens/order_detail_screen.dart';
import '../../features/order/presentation/screens/create_order_screen.dart';
import 'route_names.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: RouteNames.order,
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: RouteNames.order,
        name: RouteNames.order,
        builder: (context, state) => const OrderScreen(),
        routes: [
          GoRoute(
            path: 'create',
            name: RouteNames.createOrder,
            builder: (context, state) => const CreateOrderScreen(),
          ),
          GoRoute(
            path: ':orderId',
            name: RouteNames.orderDetail,
            builder: (context, state) => OrderDetailScreen(
              orderId: state.pathParameters['orderId']!,
            ),
          ),
        ],
      ),
    ],
  );
}
