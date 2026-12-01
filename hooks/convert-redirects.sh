#!/bin/sh
set -eu

REDIRECTS_SRC="$REPO_DIR/_redirects"
NGINX_CONF_DEST="$PUBLIC_DIR/_redirects.conf"

# Mulai dengan file kosong
echo "# Auto-generated from _redirects" > "$NGINX_CONF_DEST"

if [ -f "$REDIRECTS_SRC" ]; then
  while IFS= read -r line; do
    # Lewati komentar dan baris kosong
    case "$line" in
      \#*|"") continue ;;
    esac

    # Parse: /source /target status
    # shellcheck disable=SC2086
    set -- $line
    from="$1"; to="$2"; status="${3:-301}"

    # Konversi wildcard (/*) ke regex Nginx
    from_regex=$(echo "$from" | sed 's|/\*|/(.*)|')
    to_regex=$(echo "$to" | sed 's|:splat|$1|')

    # Hanya tangani 301/302
    if [ "$status" = "301" ]; then
      echo "rewrite ^${from_regex}$ ${to_regex} permanent;" >> "$NGINX_CONF_DEST"
    elif [ "$status" = "302" ]; then
      echo "rewrite ^${from_regex}$ ${to_regex} redirect;" >> "$NGINX_CONF_DEST"
    fi
  done < "$REDIRECTS_SRC"
fi
