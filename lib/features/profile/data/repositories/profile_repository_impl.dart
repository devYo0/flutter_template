import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_datasource.dart';

part 'profile_repository_impl.g.dart';

@riverpod
ProfileRepository profileRepository(Ref ref) =>
    ProfileRepositoryImpl(ProfileMockDataSource());

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileDataSource _ds;
  const ProfileRepositoryImpl(this._ds);

  @override
  Future<Profile> getProfile() => _ds.getProfile();

  @override
  Future<Profile> updateProfile(UpdateProfileRequest request) =>
      _ds.updateProfile(request);
}
