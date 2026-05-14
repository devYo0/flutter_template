import 'package:flutter/material.dart';
import '../../domain/entities/order.dart';

class OrderStatusFilter extends StatelessWidget {
  final OrderStatus? selected;
  final ValueChanged<OrderStatus?> onChanged;

  const OrderStatusFilter({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final statuses = [null, ...OrderStatus.values];

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: statuses.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final s = statuses[i];
          final isSelected = s == selected;
          return FilterChip(
            label: Text(s?.name ?? 'All'),
            selected: isSelected,
            onSelected: (_) => onChanged(s),
          );
        },
      ),
    );
  }
}
