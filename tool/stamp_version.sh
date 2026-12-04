#!/bin/bash
# Writes pubspec.yaml and lib/build_info.dart so the IPA version matches
# GITHUB_RUN_NUMBER. Local runs keep the build number already in pubspec.
set -euo pipefail
cd "$(dirname "$0")/.."

line="$(grep -E '^version:' pubspec.yaml)"
name="$(printf '%s\n' "$line" | sed -E 's/^version:[[:space:]]*([^+[:space:]]+).*/\1/')"
current="$(printf '%s\n' "$line" | sed -E 's/^version:[[:space:]]*[^+]*\+([0-9]+).*/\1/')"
build="${GITHUB_RUN_NUMBER:-$current}"

python3 - "$name" "$build" << 'PY'
import pathlib, re, sys
name, build = sys.argv[1], sys.argv[2]
path = pathlib.Path("pubspec.yaml")
text = path.read_text()
updated, count = re.subn(r"^version:.*$", f"version: {name}+{build}", text, count=1, flags=re.M)
if count != 1:
    raise SystemExit("pubspec.yaml has no version line")
path.write_text(updated)
pathlib.Path("lib/build_info.dart").write_text(
    "/// Stamped by tool/stamp_version.sh before an iOS release build.\n"
    f"const String kAppVersionName = '{name}';\n"
    f"const String kAppBuildNumber = '{build}';\n"
    f"const String kAppVersionLabel = '{name}+{build}';\n"
)
print(f"stamped {name}+{build}")
PY

if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
  {
    echo "version_name=${name}"
    echo "version_label=${name}+${build}"
    echo "ipa_name=qawalib-${name}.ipa"
  } >> "$GITHUB_OUTPUT"
fi
