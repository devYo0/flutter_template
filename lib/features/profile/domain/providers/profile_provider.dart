import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../entities/profile.dart';

part 'profile_provider.g.dart';

@riverpod
class ProfileNotifier extends _$ProfileNotifier {
  @override
  Future<Profile> build() =>
      ref.read(profileRepositoryProvider).getProfile();

  Future<Profile> updateProfile(UpdateProfileRequest request) async {
    final updated =
        await ref.read(profileRepositoryProvider).updateProfile(request);
    state = AsyncData(updated);
    return updated;
  }
}
