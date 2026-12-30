/// Client-side mirror of the backend password policy in
/// `AuthConfiguration`. Keeping the rules here lets the registration form
/// explain a weak password before sending it, instead of relying on a generic
/// server error.
class PasswordPolicy {
  const PasswordPolicy._();

  static const int minLength = 8;

  static final RegExp _uppercase = RegExp(r'[A-Z]');
  static final RegExp _lowercase = RegExp(r'[a-z]');
  static final RegExp _digit = RegExp(r'[0-9]');
  static final RegExp _symbol = RegExp(r'[^A-Za-z0-9]');

  static bool isSatisfied(String value) =>
      value.length >= minLength &&
      _uppercase.hasMatch(value) &&
      _lowercase.hasMatch(value) &&
      _digit.hasMatch(value) &&
      _symbol.hasMatch(value);
}
