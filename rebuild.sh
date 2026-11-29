#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

echo "Reassembling model.safetensors..."
cat chunks/model.safetensors.part_* > model.safetensors

echo "Reassembling multilingual/model.safetensors..."
cat chunks/multilingual/model.safetensors.part_* > multilingual/model.safetensors

echo "Reassembling typed-decisions/model.safetensors..."
cat chunks/typed-decisions/model.safetensors.part_* > typed-decisions/model.safetensors

echo "Verifying checksums..."
sha256sum -c SHA256SUMS

echo "Done. All files verified."
