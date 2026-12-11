enum Role { reader, librarian, admin }

extension RoleInfo on Role {
  String get title => switch (this) {
    Role.reader => 'Покупатель',
    Role.librarian => 'Менеджер',
    Role.admin => 'Администратор',
  };
  int get level => index;
}

Role roleFromJson(dynamic value) => switch ('$value'.toUpperCase()) {
  'ADMIN' => Role.admin,
  'MANAGER',
  'LIBRARIAN' => Role.librarian,
  _ => Role.reader,
};

class AppUser {
  final int id;
  final String name;
  final String email;
  final Role role;
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });
  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
    id: j['id'] is num
        ? (j['id'] as num).toInt()
        : int.tryParse('${j['id'] ?? ''}') ?? 0,
    name: (j['name'] as String?) ?? (j['username'] as String?) ?? '',
    email: (j['email'] as String?) ?? '',
    role: roleFromJson(j['role']),
  );
}

class AuthResult {
  final String accessToken;
  final String refreshToken;
  final AppUser user;
  const AuthResult({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });
  factory AuthResult.fromJson(Map<String, dynamic> j) => AuthResult(
    accessToken: (j['accessToken'] ?? j['access_token'] ?? '') as String,
    refreshToken: (j['refreshToken'] ?? j['refresh_token'] ?? '') as String,
    user: AppUser.fromJson(Map<String, dynamic>.from((j['user'] as Map?) ?? j)),
  );
}
