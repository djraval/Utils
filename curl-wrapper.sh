#!/bin/bash
# Curl wrapper that logs full request + response to a markdown file.
# Usage: source curl-wrapper.sh, then use curl normally.

curl() {
  local file="curl-$(date +%Y%m%d-%H%M%S).md"
  local hdr=$(mktemp) out=$(mktemp)

  command curl -sS -v "$@" >"$out" 2>"$hdr"
  local rc=$?
  sed -i 's/\r$//' "$hdr"

  # Format command with each flag on its own line
  local cmd="curl"
  for arg in "$@"; do
    if [[ "$arg" == -* ]]; then
      cmd+=$' \\\n  '"$arg"
    else
      cmd+=" '$arg'"
    fi
  done

  {
    printf '# CURL Request Log\n\n'
    printf '## Command\n\n```\n%s\n```\n\n' "$cmd"
    printf '## Request\n\n```http\n'
    sed -n 's/^> //p' "$hdr"
    printf '```\n\n## Response Headers\n\n```http\n'
    sed -n 's/^< //p' "$hdr"
    printf '```\n\n## Response Body\n\n```\n'
    cat "$out"
    printf '\n```\n'
  } > "$file"

  cat "$out"
  rm -f "$hdr" "$out"
  printf '\n✓ Logged to: %s\n' "$file" >&2
  return $rc
}
