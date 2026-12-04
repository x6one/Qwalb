# قوالب · Qawalib

Arabic offline template and batch-print studio, built with Flutter for iPhone and iPad. Android is not part of this app.

The home-screen name is «قوالب» and the bundle id is `app.qawalib.ios`. Release builds are unsigned on purpose: sign the IPA with a gBox certificate, then install it. GitHub Actions uploads `qawalib-unsigned.ipa` and refreshes the rolling prerelease tagged `ios-preview`.

## Current development state

This is a working iPhone studio, **not a store-ready release**. The starter library has 49 original layouts across the eight print categories plus line-art coloring sheets. The planned 2,000 reviewed templates are not produced yet. Color changes are not counted as new templates.

What you can do offline:
- Browse, search, and favorite templates. Thumbnails use the same layout engine as the PDF.
- Edit the title, the fixed line, names, and photos, with live preview on the phone.
- Turn a design into outline-only so it can be printed and colored by hand.
- See when text overflows, undo a run of typing, and export an A4 PDF with crop marks.
- Photos are saved as files with thumbnails. Nothing is uploaded.

Preview images: [docs/previews](docs/previews). Asset licenses: [LICENSES/assets.md](LICENSES/assets.md).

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
