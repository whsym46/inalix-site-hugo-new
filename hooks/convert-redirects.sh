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
      from="$1"
      to="$2"
      status="${3:-301}"
      status="${status%!}"

      # Konversi wildcard (/*) atau trailing slash opsional ke regex Nginx
      case "$from" in
        *"/*"*)
          from_re=$(printf '%s' "$from" | sed 's|/\*|/(.*)|')
          ;;
        "/")
          from_re="/"
          ;;
        *)
          from_clean="${from%/}"
          from_re="${from_clean}/?"
          ;;
      esac
      to_re=$(printf '%s' "$to" | sed 's|:splat|$1|')

      case "$status" in
        301) echo "rewrite ^${from_re}$ ${to_re} permanent;" ;;
        302) echo "rewrite ^${from_re}$ ${to_re} redirect;" ;;
        *) echo "# skip: $line" ;;
      esac
    done < "$REPO_DIR/_redirects"
  } > "$NGINX_D/redirects.conf"
fi
