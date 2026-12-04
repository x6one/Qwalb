# قوالب · Qawalib

Arabic offline template and batch-print studio, built with Flutter for iPhone and iPad. Android is not part of this app.

The home-screen name is «قوالب» and the bundle id is `app.qawalib.ios`. Release builds are unsigned on purpose: sign the IPA with a gBox certificate, then install it. GitHub Actions uploads `qawalib-unsigned.ipa` and refreshes the rolling prerelease tagged `ios-preview`.

## Current development state

This repository is an initial implementation, **not a store-ready release**. It contains 40 starter template definitions across eight categories. The planned 2,000 individually reviewed templates have not been produced. Five base decoration layouts currently underpin the starter catalog. Neither the catalog size nor passing PDF generation alone establishes design or print quality.

Implemented flows:
- Local category/search catalog, favorites and project files.
- Cold-start wordmark transition with reduced-motion handling.
- Template title, shared text, variable names, images and per-image adjustments.
- Local original-image storage and debounced atomic project writes.
- Name-list paste, multi-photo import, individual review, duplicate-copy controls.
- Color and outline coloring modes for built-in decoration. Imported backgrounds and photos retain original colors.
- Arabic PDF font embedding, local PDF preview, print/share/save and multiple tiles per A4 sheet.
- App-generated two-sided designs and confirmation before exporting missing names.

## Run

Flutter stable (the implementation environment uses 3.50.1), Dart 3.14:

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

No account or backend configuration is needed. The release app uses bundled fonts/catalog files. Printing SDKs may have platform-specific initialization that must be checked on clean installations in airplane mode.

## Release gates still open

See [docs/release-status.md](docs/release-status.md). Physical-size measurements, actual device/plugin behavior, two-sided printer flip settings and full catalog design review require real-device/printed verification.

Sources and dependency versions are pinned in pubspec.lock after dependency resolution. Fonts include their upstream license in assets/fonts/LICENSE.txt.
