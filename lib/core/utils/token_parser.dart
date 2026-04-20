/// Utility class for parsing tokens from API responses.
/// Handles common .NET JSON serialization formats:
///   - camelCase → accessToken / refreshToken
///   - PascalCase → AccessToken / RefreshToken
///   - snake_case → access_token / refresh_token
class TokenParser {
  /// Parses access and refresh tokens from API response data.
  /// Returns a map with 'accessToken' and 'refreshToken' keys if found.
  static Map<String, String?> parseTokensFromResponse(dynamic data) {
    if (data is! Map<String, dynamic>) {
      return {'accessToken': null, 'refreshToken': null};
    }

    final accessToken = (data['accessToken'] ??
        data['AccessToken'] ??
        data['access_token'] ??
        data['token'] ??
        data['Token']) as String?;

    final refreshToken = (data['refreshToken'] ??
        data['RefreshToken'] ??
        data['refresh_token']) as String?;

    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    };
  }
}
