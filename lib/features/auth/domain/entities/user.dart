class User {
  final int id;
  final String name;
  final String username;
  final String? phone;
  final String? email;
  final String? address;
  final bool isAdmin;
  final bool isActive;
  final String? lastLogin;
  final String createdAt;
  final String updatedAt;
  final int? branch;

  const User({
    required this.id,
    required this.name,
    required this.username,
    this.phone,
    this.email,
    this.address,
    required this.isAdmin,
    required this.isActive,
    this.lastLogin,
    required this.createdAt,
    required this.updatedAt,
    this.branch,
  });
}
