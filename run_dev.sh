#!/bin/bash
# Convenience wrapper: loads GEMINI_API_KEY from the git-ignored .env file
# and passes it to `flutter run` via --dart-define, so it never needs to be
# retyped or hardcoded in source. Any extra args (e.g. `-d <device-id>`,
# `--release`) are forwarded to flutter run as-is.
set -e
cd "$(dirname "$0")"

if [ ! -f .env ]; then
  echo "Missing .env — create one with GEMINI_API_KEY=AIza... (see README §6)"
  exit 1
fi

set -a
source .env
set +a

flutter run --dart-define=GEMINI_API_KEY="$GEMINI_API_KEY" "$@"
