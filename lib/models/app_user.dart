// =============================================================================
// Modèle AppUser — représente un utilisateur avec son rôle (étudiant/gérant).
// Le rôle détermine les permissions et l'interface affichée.
// =============================================================================

enum UserRole { student, manager }

extension UserRoleLabel on UserRole {
  String get label => this == UserRole.manager ? 'Gerant' : 'Etudiant';

  static UserRole fromName(String value) {
    return UserRole.values.firstWhere(
      (role) => role.name == value,
      orElse: () => UserRole.student,
    );
  }
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.phone = '',
    this.department = '',
  });

  final String id;
  final String name;
  final String email;
  final String password;
  final UserRole role;
  final String phone;
  final String department;

  AppUser copyWith({
    String? name,
    String? email,
    String? password,
    UserRole? role,
    String? phone,
    String? department,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      department: department ?? this.department,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'password': password,
        'role': role.name,
        'phone': phone,
        'department': department,
      };

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role.name,
        'phone': phone,
        'department': department,
        'updatedAt': DateTime.now().toIso8601String(),
      };

  factory AppUser.fromMap(Map<dynamic, dynamic> map) {
    return AppUser(
      id: map['id'] as String,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      password: map['password'] as String? ?? '',
      role: UserRoleLabel.fromName(map['role'] as String? ?? 'student'),
      phone: map['phone'] as String? ?? '',
      department: map['department'] as String? ?? '',
    );
  }

  factory AppUser.fromJson(Map<dynamic, dynamic> map) => AppUser.fromMap(map);
}
