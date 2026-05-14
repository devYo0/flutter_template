import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/screen_effect.dart';

// ---------------------------------------------------------------------------
// Shared handler — ใช้ได้ทั้ง ConsumerWidget และ ConsumerStatefulWidget
// ---------------------------------------------------------------------------

void handleScreenEffect(BuildContext context, ScreenEffect effect) {
  switch (effect) {
    case StartAppLoading():
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const PopScope(
          canPop: false,
          child: ColoredBox(
            color: Colors.black45,
            child: Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          ),
        ),
      );

    case StopAppLoading():
      if (Navigator.of(context).canPop()) Navigator.of(context).pop();

    case ShowSnackBar(:final message, :final isError):
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError
              ? Theme.of(context).colorScheme.error
              : Colors.green.shade600,
        ),
      );

    case NavigateTo(:final route, :final extra):
      context.go(route, extra: extra);

    case NavigateBack(:final result):
      Navigator.of(context).pop(result);

    case ShowDialog(:final title, :final message, :final onConfirm):
      showAdaptiveDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            if (onConfirm != null)
              FilledButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  onConfirm();
                },
                child: const Text('Confirm'),
              ),
          ],
        ),
      );

    default:
      break;
  }
}

// ---------------------------------------------------------------------------
// ConsumerWidget — เรียก listenEffect() ใน build()
// ---------------------------------------------------------------------------

/// ใช้ใน ConsumerWidget.build เพื่อ listen effect โดยไม่ต้องแปลงเป็น StatefulWidget
///
/// ```dart
/// @override
/// Widget build(BuildContext context, WidgetRef ref) {
///   listenEffect(context, ref, myProvider.select((s) => s.effect));
///   ...
/// }
/// ```
void listenEffect(
  BuildContext context,
  WidgetRef ref,
  ProviderListenable<ScreenEffect?> provider, {
  void Function(ScreenEffect)? onEffect,
}) {
  ref.listen(provider, (_, effect) {
    if (effect == null) return;
    (onEffect ?? (e) => handleScreenEffect(context, e))(effect);
  });
}

// ---------------------------------------------------------------------------
// ConsumerStatefulWidget — ใช้เป็น mixin บน ConsumerState
// ---------------------------------------------------------------------------

mixin ScreenEffectMixin<T extends ConsumerStatefulWidget>
    on ConsumerState<T> {
  void listenEffectMixin(ProviderListenable<ScreenEffect?> provider) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.listenManual(provider, (_, effect) {
        if (effect == null) return;
        handleEffect(effect);
      });
    });
  }

  @protected
  void handleEffect(ScreenEffect effect) =>
      handleScreenEffect(context, effect);
}
