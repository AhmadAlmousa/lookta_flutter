#!/usr/bin/env bash

set -euo pipefail

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
config_file="${LOOKTA_DART_DEFINE_FILE:-"$project_root/config/app_config.json"}"
flutter_bin="${FLUTTER_BIN:-}"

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

cd "$project_root"

"$flutter_bin" build apk \
  --debug \
  --flavor dev \
  --target-platform android-arm64 \
  --split-per-abi \
  --dart-define-from-file="$config_file"
