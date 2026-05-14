class Profile {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;

  const Profile({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
  });

  Profile copyWith({String? name, String? email, String? avatarUrl}) =>
      Profile(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        avatarUrl: avatarUrl ?? this.avatarUrl,
      );
}

class UpdateProfileRequest {
  final String name;
  final String email;

  const UpdateProfileRequest({required this.name, required this.email});
}
