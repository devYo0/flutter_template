import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../shared/providers/base_screen_state.dart';
import '../../../../shared/providers/screen_effect.dart';
import '../../../../shared/providers/screen_notifier_mixin.dart';
import '../../domain/entities/profile.dart';
import '../../domain/providers/profile_provider.dart';

part 'profile_screen_provider.g.dart';

class ProfileScreenState extends BaseScreenState {
  final bool isEditing;

  const ProfileScreenState({
    super.effect,
    this.isEditing = false,
  });

  @override
  ProfileScreenState copyWithEffect(ScreenEffect? effect) =>
      ProfileScreenState(effect: effect, isEditing: isEditing);

  ProfileScreenState copyWith({bool? isEditing}) =>
      ProfileScreenState(effect: effect, isEditing: isEditing ?? this.isEditing);
}

@riverpod
class ProfileScreenNotifier extends _$ProfileScreenNotifier
    with ScreenNotifierMixin<ProfileScreenState> {
  @override
  ProfileScreenState build() => const ProfileScreenState();

  void startEditing() => state = state.copyWith(isEditing: true);

  void cancelEditing() => state = state.copyWith(isEditing: false);

  Future<void> saveProfile(UpdateProfileRequest request) async {
    emit(const StartAppLoading());
    try {
      await ref.read(profileNotifierProvider.notifier).updateProfile(request);
      emit(const StopAppLoading());
      emit(const ShowSnackBar('บันทึกสำเร็จ'));
      state = state.copyWith(isEditing: false);
    } catch (e) {
      emit(const StopAppLoading());
      emit(ShowSnackBar(e.toString(), isError: true));
    }
  }
}
