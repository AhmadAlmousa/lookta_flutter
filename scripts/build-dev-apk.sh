#!/usr/bin/env bash

set -euo pipefail

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
config_file="${LOOKTA_DART_DEFINE_FILE:-"$project_root/config/app_config.json"}"
flutter_bin="${FLUTTER_BIN:-}"
flutter_ndk_version="28.2.13676358"

if [[ -z "$flutter_bin" ]]; then
  flutter_bin="$(command -v flutter || true)"
fi

if [[ -z "$flutter_bin" && -x /home/ahmad/flutter/bin/flutter ]]; then
  flutter_bin="/home/ahmad/flutter/bin/flutter"
fi

if [[ -z "$flutter_bin" ]]; then
  echo "Flutter was not found. Add it to PATH or set FLUTTER_BIN." >&2
  exit 127
fi

if [[ ! -f "$config_file" ]]; then
  echo "Missing local build configuration: $config_file" >&2
  echo "Copy config/app_config.json.example to config/app_config.json," >&2
  echo "then add this project's public Supabase URL and publishable key." >&2
  exit 2
fi

android_sdk_root="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
if [[ -z "$android_sdk_root" && -f "$project_root/android/local.properties" ]]; then
  android_sdk_root="$(
    sed -n 's/^sdk\.dir=//p' "$project_root/android/local.properties" | head -1
  )"
fi

android_ndk_home="${LOOKTA_ANDROID_NDK_HOME:-${ANDROID_NDK_HOME:-}}"
if [[ -z "$android_ndk_home" && -n "$android_sdk_root" ]]; then
  android_ndk_home="$android_sdk_root/ndk/$flutter_ndk_version"
fi

if [[ ! -d "$android_ndk_home" ]]; then
  echo "Android NDK $flutter_ndk_version was not found." >&2
  echo "Install it or set LOOKTA_ANDROID_NDK_HOME to a compatible NDK." >&2
  exit 2
fi

# Flutter's native-assets resolver otherwise chooses the newest installed NDK,
# which can differ from the NDK selected by the Flutter Gradle plugin.
export ANDROID_NDK_HOME="$android_ndk_home"

cd "$project_root"

"$flutter_bin" build apk \
  --debug \
  --flavor dev \
  --target-platform android-arm64 \
  --split-per-abi \
  --dart-define-from-file="$config_file"
