import 'screen_effect.dart';

abstract class BaseScreenState {
  const BaseScreenState({this.effect});

  final ScreenEffect? effect;

  BaseScreenState copyWithEffect(ScreenEffect? effect);
}

class ScreenState extends BaseScreenState {
  const ScreenState({super.effect});

  @override
  ScreenState copyWithEffect(ScreenEffect? effect) =>
      ScreenState(effect: effect);
}
