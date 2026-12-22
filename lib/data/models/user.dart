/// An account. Only the password hash and its salt are stored,
/// never the password itself.
class User {
  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final String salt;
  final String avatarPath;
  final String preferredStyle;
  final String location;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.salt,
    this.avatarPath = '',
    this.preferredStyle = '',
    this.location = '',
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'password_hash': passwordHash,
        'salt': salt,
        'avatar_path': avatarPath,
        'preferred_style': preferredStyle,
        'location': location,
      };

  factory User.fromMap(Map<String, Object?> map) => User(
        id: map['id'] as String,
        name: map['name'] as String,
        email: map['email'] as String,
        passwordHash: map['password_hash'] as String,
        salt: map['salt'] as String,
        avatarPath: map['avatar_path'] as String? ?? '',
        preferredStyle: map['preferred_style'] as String? ?? '',
        location: map['location'] as String? ?? '',
      );
}
