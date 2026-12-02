#!/bin/sh
set -eu

cd "$REPO_DIR"

# Generate konfigurasi Nginx dari _redirects (jika ada)
NGINX_D=${NGINX_D:-/app/private/nginx.d}
mkdir -p "$NGINX_D"
rm -f "$NGINX_D"/redirects.conf

<<<<<<< HEAD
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
=======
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
>>>>>>> 0189a56 (sesuikan path convert redirect)
fi
