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
  static const String patreon = 'https://patreon.com/uplifted_rockband';
  static const String liberapay = 'https://liberapay.com/uplifted-rockband';

  /// Android APKs attached to every GitHub release.
  static const String githubReleases =
      'https://github.com/upliftedrockband/Hodler/releases';

  /// Obtainium's web redirect: it opens the app with Hodler's GitHub source
  /// prefilled, so updates arrive straight from the releases above.
  static const String obtainium =
      'https://apps.obtainium.imranr.dev/redirect?r=obtainium://app/'
      '%7B%22id%22%3A%22app.upliftedrockband.hodler%22%2C%22url%22%3A%22'
      'https%3A%2F%2Fgithub.com%2Fupliftedrockband%2FHodler%22%2C%22author'
      '%22%3A%22upliftedrockband%22%2C%22name%22%3A%22Hodler%22%7D';

  /// Hodler's one-click listing in the Zenith catalogue.
  static const String zenith = 'https://zenith.hosting/host/hodler';

  /// The PikaPods suggestion: PikaPods lists apps once enough people ask.
  static const String pikaPodsVote =
      'https://feedback.pikapods.com/posts/1326/hodler-self-hosted-bitcoin-portfolio-tracker';

  /// Hodler's Umbrel community app store (store id `upliftedrockband`).
  static const String umbrelCommunityStore =
      'https://github.com/upliftedrockband/umbrel-app-store';

  /// The Start9 Community Registry, where the StartOS package is listed.
  static const String start9Community =
      'https://community-registry.start9.com/';

  /// Project on-chain donation address. The donation dialog builds its QR code
  /// and "Open in wallet" link from this single value.
  static const String bitcoinDonationAddress =
      'bc1qs7khfzcj04z6664xdp7mkn9vn9vdkvkltd6sua';
}
