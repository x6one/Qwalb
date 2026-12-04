#!/bin/bash
# Turn a Flutter --no-codesign Runner.app into an IPA that gBox/zsign can re-sign.
#
# Flutter's device build leaves two problems signers treat as a damaged bundle:
# the AOT App binary and the objective_c native asset are single-slice FAT
# Mach-Os (magic CAFEBABE) rather than thin arm64, and App is mode 0644.
# Embedded frameworks also still carry Flutter's _CodeSignature, and
# Flutter.framework is shipped as mode 0700. Strip all of that before zipping.
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "usage: package_ipa.sh <Runner.app> <output.ipa>" >&2
  exit 2
fi

SOURCE_APP=$1
mkdir -p "$(dirname "$2")"
OUTPUT="$(cd "$(dirname "$2")" && pwd)/$(basename "$2")"
if [[ ! -d "$SOURCE_APP" ]]; then
  echo "missing app: $SOURCE_APP" >&2
  exit 1
fi

STAGE=$(mktemp -d)
cleanup() { rm -rf "$STAGE"; }
trap cleanup EXIT

mkdir -p "$STAGE/Payload"
ditto "$SOURCE_APP" "$STAGE/Payload/Runner.app"
APP="$STAGE/Payload/Runner.app"

while IFS= read -r -d '' signature_dir; do
  rm -rf "$signature_dir"
done < <(find "$APP" -type d -name '_CodeSignature' -print0)
find "$APP" -name 'embedded.mobileprovision' -type f -delete
find "$APP" -name 'CodeResources' -type f -delete

while IFS= read -r -d '' binary; do
  if ! file -b "$binary" | grep -q 'Mach-O'; then
    continue
  fi
  # A one-architecture FAT file still starts with CAFEBABE. zsign/gBox treat
  # that as a damaged Mach-O unless it is thinned to a raw arm64 slice.
  if lipo -info "$binary" | grep -q 'Architectures in the fat file'; then
    lipo "$binary" -thin arm64 -output "$binary.thin"
    mv "$binary.thin" "$binary"
  fi
  if codesign -d "$binary" >/dev/null 2>&1; then
    codesign --remove-signature "$binary"
  fi
  chmod 755 "$binary"
done < <(find "$APP" -type f -print0)

find "$APP" -type d -exec chmod 755 {} +
while IFS= read -r -d '' regular; do
  if file -b "$regular" | grep -q 'Mach-O'; then
    chmod 755 "$regular"
  else
    chmod 644 "$regular"
  fi
done < <(find "$APP" -type f -print0)

# Keep symlinks (zip -y) and drop Apple extra fields (zip -X) that confuse
# on-device unzippers. Permissions stay in the Unix external attributes.
mkdir -p "$(dirname "$OUTPUT")"
rm -f "$OUTPUT"
(
  cd "$STAGE"
  zip -y -r -X "$OUTPUT" Payload
)

python3 "$(dirname "$0")/check_ipa.py" "$OUTPUT"
echo "packaged $OUTPUT"
unzip -l "$OUTPUT" | head -n 15
shasum -a 256 "$OUTPUT"
file "$APP/Runner" "$APP/Frameworks/App.framework/App" \
  "$APP/Frameworks/objective_c.framework/objective_c" \
  "$APP/Frameworks/Flutter.framework/Flutter" \
  "$APP/Frameworks/printing.framework/printing"
lipo -info "$APP/Frameworks/App.framework/App" \
  "$APP/Frameworks/objective_c.framework/objective_c" \
  "$APP/Runner"
plutil -lint "$APP/Info.plist" \
  "$APP/Frameworks/App.framework/Info.plist" \
  "$APP/Frameworks/Flutter.framework/Info.plist" \
  "$APP/Frameworks/objective_c.framework/Info.plist" \
  "$APP/Frameworks/printing.framework/Info.plist"
