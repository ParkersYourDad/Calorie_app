#!/usr/bin/env bash
set -euo pipefail

if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter SDK is required. Install Flutter stable 3.44+ first." >&2
  exit 1
fi

flutter create \
  --platforms=android,ios \
  --org com.nourishapp \
  --project-name nourish \
  .

python3 tool/configure_deep_links.py
