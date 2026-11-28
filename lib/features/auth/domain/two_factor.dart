enum TwoFactorMethod {
  totp('totp'),
  recoveryCode('recoveryCode');

  const TwoFactorMethod(this.wireValue);

  final String wireValue;

  static TwoFactorMethod fromWire(String? value) {
    final normalized = value?.trim().toLowerCase();
    return normalized == 'recoverycode'
        ? TwoFactorMethod.recoveryCode
        : TwoFactorMethod.totp;
  }
}

class TwoFactorChallenge {
  const TwoFactorChallenge({
    required this.token,
    required this.methods,
    this.email,
  });

  final String token;
  final String? email;
  final List<TwoFactorMethod> methods;
}

class TwoFactorStatus {
  const TwoFactorStatus({
    required this.totpEnabled,
    required this.recoveryCodesRemaining,
    required this.methods,
  });

  final bool totpEnabled;
  final int recoveryCodesRemaining;
  final List<TwoFactorMethod> methods;
}

class TwoFactorSetup {
  const TwoFactorSetup({
    required this.sharedKey,
    required this.authenticatorUri,
  });

  final String sharedKey;
  final String authenticatorUri;
}

class IssuedTokens {
  const IssuedTokens({required this.accessToken, this.refreshToken});

  final String accessToken;
  final String? refreshToken;
}

String? twoFactorReadString(dynamic data, List<String> keys) {
  if (data is! Map) return null;
  for (final key in keys) {
    final value = data[key];
    if (value is String && value.trim().isNotEmpty) {
      return value;
    }
  }
  return null;
}

bool? twoFactorReadBool(dynamic data, List<String> keys) {
  if (data is! Map) return null;
  for (final key in keys) {
    final value = data[key];
    if (value is bool) return value;
    if (value is String) {
      if (value.toLowerCase() == 'true') return true;
      if (value.toLowerCase() == 'false') return false;
    }
  }
  return null;
}

int? twoFactorReadInt(dynamic data, List<String> keys) {
  if (data is! Map) return null;
  for (final key in keys) {
    final value = data[key];
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) return parsed;
    }
  }
  return null;
}

List<String> twoFactorReadStringList(dynamic data, List<String> keys) {
  if (data is! Map) return const [];
  for (final key in keys) {
    final value = data[key];
    if (value is List) {
      return value.whereType<String>().toList(growable: false);
    }
  }
  return const [];
}

List<TwoFactorMethod> twoFactorReadMethods(dynamic data) {
  final raw = twoFactorReadStringList(data, const [
    'twoFactorMethods',
    'TwoFactorMethods',
    'methods',
    'Methods',
  ]);
  if (raw.isEmpty) {
    return const [TwoFactorMethod.totp];
  }
  final methods = raw.map(TwoFactorMethod.fromWire).toSet().toList();
  return methods;
}
