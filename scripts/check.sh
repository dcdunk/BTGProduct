#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
# npm test is left out: it fails on HEAD (better-sqlite3 native module built for a different Node version)
npx tsc --noEmit
npm run lint
