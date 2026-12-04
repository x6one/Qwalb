# قوالب — iOS 0.5.0
Offline Arabic child-photo character and school printing studio.

The approved catalog contains 12 original generated characters with color/line art, a school passport and formal frame. It replaces the geometric catalog.

Bundled assets, fonts, masks and the shared preview/PDF composer work locally. iOS imports use Apple Vision, largest-face selection and EXIF normalization. Review automatic placement before export.

Run flutter pub get, flutter analyze, flutter test.
Generate previews with UPDATE_PREVIEWS=1 UPDATE_APP_PREVIEWS=1 flutter test.
See docs/release-status.md for device-validation gates. tool/check_ipa.py remains mandatory in CI. PR #1 requires Ahmed's permission before merging.
