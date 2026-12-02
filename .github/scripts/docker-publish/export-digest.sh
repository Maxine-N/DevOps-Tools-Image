#!/usr/bin/env bash
set -euo pipefail

if [[ ! "$DIGEST" =~ ^sha256:[0-9a-f]{64}$ ]]; then
  echo "Invalid image digest: $DIGEST" >&2
  exit 1
fi

mkdir -p "$RUNNER_TEMP/digests"
touch "$RUNNER_TEMP/digests/${DIGEST#sha256:}"
