#!/usr/bin/env bash
set -euo pipefail

cd "$1"
shopt -s nullglob
digests=(*)
if [ "${#digests[@]}" -ne 2 ]; then
  echo "Expected two image digests, found ${#digests[@]}" >&2
  exit 1
fi
if [ -z "$TAGS" ]; then
  echo "No image tags found" >&2
  exit 1
fi

args=()
while IFS= read -r tag; do
  args+=(-t "$tag")
done <<< "$TAGS"
image="${REGISTRY}/${IMAGE_NAME,,}"
for digest in "${digests[@]}"; do
  args+=("${image}@sha256:${digest}")
done
docker buildx imagetools create "${args[@]}"
