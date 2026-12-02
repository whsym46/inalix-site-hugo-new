#!/bin/sh
set -eu

cd "$REPO_DIR"

# Generate konfigurasi Nginx dari _redirects (jika ada)
NGINX_D=${NGINX_D:-/app/private/nginx.d}
mkdir -p "$NGINX_D"
rm -f "$NGINX_D"/redirects.conf

if [ -f "$REPO_DIR/_redirects" ]; then
  {
    echo "# Auto-generated from _redirects"
    while IFS= read -r line; do
      case "$line" in
      \#* | "") continue ;;
      esac
      set -- $line
      from="$1"
      to="$2"
      status="${3:-301}"
      from_re=$(echo "$from" | sed 's|/\*|/(.*)|')
      to_re=$(echo "$to" | sed 's|:splat|$1|')
      case "$status" in
      301*) echo "rewrite ^${from_re}$ ${to_re} permanent;" ;;
      302*) echo "rewrite ^${from_re}$ ${to_re} redirect;" ;;
      *) echo "# skip: $line" ;;
      esac
    done <"$REPO_DIR/_redirects"
  } >"$NGINX_D/redirects.conf"
fi
