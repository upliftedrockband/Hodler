import 'package:jwt_decoder/jwt_decoder.dart';

/// The role an administrator's access token carries.
const adminRole = 'Admin';

/// Claim names ASP.NET Core may use for roles in a JWT. The short `role` name
/// is the JSON web token convention; the schema URI is what
/// `ClaimTypes.Role` serializes to when the handler does not map it.
const _roleClaims = [
  'role',
  'roles',
  'http://schemas.microsoft.com/ws/2008/06/identity/claims/role',
];

/// The roles in [token], or an empty set for a missing or malformed token.
///
/// A single role is serialized as a string and several as a list, so both
/// shapes are accepted.
Set<String> rolesFromAccessToken(String? token) {
  if (token == null || token.isEmpty) return const {};
  try {
    final claims = JwtDecoder.decode(token);
    final roles = <String>{};
    for (final claim in _roleClaims) {
      final value = claims[claim];
      if (value is String && value.trim().isNotEmpty) {
        roles.add(value.trim());
      } else if (value is List) {
        roles.addAll(
          value
              .whereType<String>()
              .map((role) => role.trim())
              .where((role) => role.isNotEmpty),
        );
      }
    }
    return roles;
  } catch (_) {
    return const {};
  }
}

/// Whether [token] belongs to an administrator.
///
/// This only decides which settings the client shows; every admin endpoint is
/// authorized by the server, which answers 403 for anyone else.
bool isAdminFromAccessToken(String? token) => rolesFromAccessToken(
  token,
).any((role) => role.toLowerCase() == adminRole.toLowerCase());
