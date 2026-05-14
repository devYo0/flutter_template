import '../../domain/entities/profile.dart';

abstract interface class ProfileDataSource {
  Future<Profile> getProfile();
  Future<Profile> updateProfile(UpdateProfileRequest request);
}

class ProfileMockDataSource implements ProfileDataSource {
  Profile _current = const Profile(
    id: 'user_1',
    name: 'John Doe',
    email: 'john@example.com',
  );

  @override
  Future<Profile> getProfile() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _current;
  }

  @override
  Future<Profile> updateProfile(UpdateProfileRequest request) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _current = _current.copyWith(name: request.name, email: request.email);
    return _current;
  }
}
