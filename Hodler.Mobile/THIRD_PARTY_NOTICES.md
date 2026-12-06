# Third-party notices

Hodler itself is licensed under the GNU Affero General Public License v3.0 only
(`LICENSE` at the repository root).

## Fonts

- **Inter** — Copyright (c) 2016 The Inter Project Authors. SIL Open Font
  License 1.1. License text: `assets/fonts/Inter-OFL.txt`.
- **JetBrains Mono** — Copyright 2020 The JetBrains Mono Project Authors. SIL
  Open Font License 1.1. License text: `assets/fonts/JetBrainsMono-OFL.txt`.

Both font families are bundled; nothing is fetched from Google Fonts at
runtime.

## Flutter and Dart packages

The client is built with Flutter and Dart (BSD-3-Clause). Every direct and
transitive Dart dependency is published on <https://pub.dev> and distributed
under a free-software license (MIT, BSD-3-Clause, or Apache-2.0). The exact
versions and package sources are recorded in `Hodler.Mobile/pubspec.lock`, and
each package ships its own `LICENSE` in its source archive. Direct dependencies
include:

cupertino_icons, get_it, dio, provider, flutter_spinkit, equatable,
flutter_bloc, signalr_netcore, flutter_secure_storage, jwt_decoder, dartz,
intl, fl_chart, path_provider, file_picker, url_launcher, flutter_slidable,
web, image_picker, world_flags, qr_flutter, local_auth, package_info_plus.

## Artwork and images

- The Hodler mark, wordmark, launcher icon, splash artwork, interface graphics
  and screenshots are original project assets, distributed under
  AGPL-3.0-only.
- The landing hero photograph is by Norman Wozny on Unsplash and is used under
  the Unsplash License. Source, author and modifications are recorded in
  `Hodler.Mobile/assets/ATTRIBUTION.md`.
- Flag graphics come from the `world_flags` package assets; see that package's
  license.
- Wallet and exchange brand marks under `Hodler.Mobile/assets/images/` are used
  only to identify the corresponding products and remain the property of their
  owners. They are not modified and do not imply endorsement.
