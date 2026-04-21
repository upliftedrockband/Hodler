/// Utility class for parsing tokens from API responses.
class TokenParser {
  /// Parses access and refresh tokens from API response data.
  /// Returns a map with 'accessToken' and 'refreshToken' keys if found.
  static Map<String, String?> parseTokensFromResponse(dynamic data) {
    if (data is! Map<String, dynamic>) {
      return {'accessToken': null, 'refreshToken': null};
    }

    final accessToken = data['accessToken'] as String?;
    final refreshToken = data['refreshToken'] as String?;

    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    };
  }
}
