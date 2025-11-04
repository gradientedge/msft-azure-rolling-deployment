#!/usr/bin/env bash
set -euo pipefail

# Preconditions
for bin in az curl node npm func; do
  command -v "$bin" >/dev/null || {
    echo "Missing required tool: $bin"
    exit 1
  }
done

echo "Cleaning and installing dev deps"
rm -rf dist

echo "Building application"
npm run build

# We already built JS; avoid TypeScript rebuild during publish
pushd dist
func azure functionapp publish "${FUNCTION_NAME}" --javascript
#--verbose --debug
popd

sleep 5
