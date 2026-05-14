sealed class ScreenEffect {
  const ScreenEffect();
}

class NavigateTo extends ScreenEffect {
  final String route;
  final Object? extra;
  const NavigateTo(this.route, {this.extra});
}

class NavigateBack extends ScreenEffect {
  final Object? result;
  const NavigateBack({this.result});
}

class ShowDialog extends ScreenEffect {
  final String title;
  final String message;
  final void Function()? onConfirm;
  const ShowDialog({
    required this.title,
    required this.message,
    this.onConfirm,
  });
}

class StartAppLoading extends ScreenEffect {
  const StartAppLoading();
}

class StopAppLoading extends ScreenEffect {
  const StopAppLoading();
}


class ShowBottomSheet extends ScreenEffect {
  final String type;
  const ShowBottomSheet(this.type);
}

class ShowSnackBar extends ScreenEffect {
  final String message;
  final bool isError;
  const ShowSnackBar(this.message, {this.isError = false});
}
