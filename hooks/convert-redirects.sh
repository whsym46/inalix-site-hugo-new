#!/bin/sh
set -eu

REDIRECTS_SRC="$REPO_DIR/_redirects"
NGINX_CONF_DEST="$PUBLIC_DIR/_redirects.conf"

# Mulai dengan file kosong
echo "# Auto-generated from _redirects" > "$NGINX_CONF_DEST"

if [ -f "$REDIRECTS_SRC" ]; then
  while IFS= read -r line || [ -n "$line" ]; do
    # Hapus CR (\r) jika ada dan lewati komentar atau baris kosong
    line=$(printf '%s' "$line" | tr -d '\r')
    case "$line" in
      \#*|"") continue ;;
    esac

    # Parse: /source /target status
    # shellcheck disable=SC2086
    set -- $line
    [ $# -lt 2 ] && continue
    from="$1"; to="$2"; status="${3:-301}"

    # Hapus tanda '!' dari status Netlify (misal 301! -> 301)
    status="${status%!}"

    # Konversi wildcard (/*) atau trailing slash opsional ke regex Nginx
    case "$from" in
      *"/*"*)
        from_regex=$(printf '%s' "$from" | sed 's|/\*|/(.*)|')
        ;;
      "/")
        from_regex="/"
        ;;
      *)
        from_clean="${from%/}"
        from_regex="${from_clean}/?"
        ;;
    esac
    to_regex=$(printf '%s' "$to" | sed 's|:splat|$1|')

    # Hanya tangani 301/302
    if [ "$status" = "301" ]; then
      echo "rewrite ^${from_regex}$ ${to_regex} permanent;" >> "$NGINX_CONF_DEST"
    elif [ "$status" = "302" ]; then
      echo "rewrite ^${from_regex}$ ${to_regex} redirect;" >> "$NGINX_CONF_DEST"
    fi
  done < "$REDIRECTS_SRC"
fi
