class TokenParser {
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
