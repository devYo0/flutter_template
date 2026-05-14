import 'base_screen_state.dart';
import 'screen_effect.dart';

mixin ScreenNotifierMixin<T extends BaseScreenState> {
  T get state;
  set state(T value);

  void emit(ScreenEffect effect) {
    state = state.copyWithEffect(effect) as T;
  }

  void clearEffect() {
    state = state.copyWithEffect(null) as T;
  }
}
