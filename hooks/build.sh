#!/bin/sh
set -eu

cd "$REPO_DIR"

# Hugoplate memerlukan Hugo Modules dan npm build
hugo mod get
npm install
npm run build

# Salin hasil build ke nginx root
# Hugoplate biasanya menghasilkan output di public/
cp -rf "$REPO_DIR/public/." "$PUBLIC_DIR/"
