#!/bin/sh
set -eu

cd "$REPO_DIR"

# Hugoplate memerlukan Hugo Modules dan npm build
npm install
npm run build
p -rf "$REPO_DIR/public/." "$PUBLIC_DIR/"
