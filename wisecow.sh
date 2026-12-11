#!/usr/bin/env bash

set -euo pipefail

SRVPORT="${SRVPORT:-4499}"
RSPFILE="${RSPFILE:-/tmp/wisecow-response}"

cleanup() {
  rm -f "$RSPFILE"
}
trap cleanup EXIT

get_api() {
  local line
  IFS= read -r line || return 1
  while IFS= read -r line && [[ -n "${line%$'\r'}" ]]; do
    :
  done
}

html_escape() {
  sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'
}

handleRequest() {
  get_api || return 0

  local mod wisdom
  mod="$(fortune)"
  wisdom="$(cowsay "$mod" | html_escape)"
  local content="<html><body><pre>${wisdom}</pre></body></html>"
  local content_length
  content_length="$(printf %s "$content" | wc -c)"

  cat >"$RSPFILE" <<EOF
HTTP/1.1 200 OK
Content-Type: text/html; charset=utf-8
Content-Length: ${content_length}
Connection: close

${content}
EOF
}

prerequisites() {
  if ! command -v cowsay >/dev/null 2>&1 ||
     ! command -v fortune >/dev/null 2>&1 ||
     ! command -v nc >/dev/null 2>&1; then
    echo "Install cowsay, fortune, and netcat prerequisites." >&2
    return 1
  fi
}

main() {
  prerequisites

  rm -f "$RSPFILE"
  mkfifo "$RSPFILE"

  echo "Wisdom served on port=$SRVPORT..."

  while true; do
    cat "$RSPFILE" | nc -lN "$SRVPORT" | handleRequest
    sleep 0.01
  done
}

main
