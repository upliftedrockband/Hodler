/// One account as `GET /api/Admin/users` lists it.
class AdminUser {
  final String id;
  final String email;
  final String? displayName;
  final bool isAdmin;
  final bool mustChangePassword;
  final bool twoFactorEnabled;
  final DateTime? createdAt;

  /// True for the administrator who is looking at the list.
  final bool isCurrentUser;

  const AdminUser({
    required this.id,
    required this.email,
    this.displayName,
    this.isAdmin = false,
    this.mustChangePassword = false,
    this.twoFactorEnabled = false,
    this.createdAt,
    this.isCurrentUser = false,
  });

  /// Null when the item has no id or email, so one malformed row cannot hide
  /// the rest of the list.
  static AdminUser? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final email = json['email'];
    if (id == null || email is! String || email.isEmpty) return null;

    final displayName = json['displayName'];
    final createdAt = json['createdAt'];
    return AdminUser(
      id: id.toString(),
      email: email,
      displayName: displayName is String && displayName.trim().isNotEmpty
          ? displayName.trim()
          : null,
      isAdmin: json['isAdmin'] == true,
      mustChangePassword: json['mustChangePassword'] == true,
      twoFactorEnabled: json['twoFactorEnabled'] == true,
      createdAt: createdAt is String ? DateTime.tryParse(createdAt) : null,
      isCurrentUser: json['isCurrentUser'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'displayName': displayName,
    'isAdmin': isAdmin,
    'mustChangePassword': mustChangePassword,
    'twoFactorEnabled': twoFactorEnabled,
    'createdAt': createdAt?.toIso8601String(),
    'isCurrentUser': isCurrentUser,
  };
}

/// The answer to `POST /api/Admin/users`: the new account and the temporary
/// password the administrator hands over once.
class CreatedAdminUser {
  final String id;
  final String email;
  final String temporaryPassword;

  const CreatedAdminUser({
    required this.id,
    required this.email,
    required this.temporaryPassword,
  });

  static CreatedAdminUser? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final email = json['email'];
    final password = json['temporaryPassword'];
    if (id == null || email is! String || password is! String) return null;
    if (password.isEmpty) return null;
    return CreatedAdminUser(
      id: id.toString(),
      email: email,
      temporaryPassword: password,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'temporaryPassword': temporaryPassword,
  };
}

/// Instance-wide switches an administrator controls (`/api/Admin/settings`).
class InstanceSettings {
  /// Whether the instance fetches bitcoin headlines and the fear and greed
  /// index from third-party services.
  final bool marketFeedsEnabled;

  const InstanceSettings({required this.marketFeedsEnabled});

  static InstanceSettings? fromJson(Map<String, dynamic> json) {
    final enabled = json['marketFeedsEnabled'];
    if (enabled is! bool) return null;
    return InstanceSettings(marketFeedsEnabled: enabled);
  }

  Map<String, dynamic> toJson() => {'marketFeedsEnabled': marketFeedsEnabled};
}
