#!/bin/sh
set -eu

cd "$REPO_DIR"

npm install
npm run build
cp -rf "$REPO_DIR/public/." "$PUBLIC_DIR/"
