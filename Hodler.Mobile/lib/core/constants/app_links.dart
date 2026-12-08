/// Canonical external links used across the app.
///
/// Keep every link in one place so repository or donation pages only have to
/// be updated once.
class AppLinks {
  static const String githubRepository =
      'https://github.com/upliftedrockband/Hodler';
  static const String githubIssues =
      'https://github.com/upliftedrockband/Hodler/issues';
  static const String agplLicense =
      'https://www.gnu.org/licenses/agpl-3.0.html';
  static const String buyMeACoffee =
      'https://buymeacoffee.com/upliftedrockband';
  static const String koFi = 'https://ko-fi.com/upliftedrockband';

  /// Project on-chain donation address. The donation dialog builds its QR code
  /// and "Open in wallet" link from this single value.
  static const String bitcoinDonationAddress =
      'bc1qs7khfzcj04z6664xdp7mkn9vn9vdkvkltd6sua';
}
