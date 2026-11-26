#!/usr/bin/env bash
# Queries the GTM Tool Finder API and writes step outputs. Inputs come from the environment.
set -euo pipefail

BASE="${GTM_TOOL_FINDER_API:-https://gtm-tool-finder-api.jaizendra.workers.dev}"
LIMIT="${IN_LIMIT:-10}"

if ! [[ "$LIMIT" =~ ^[0-9]+$ ]] || (( LIMIT < 1 || LIMIT > 100 )); then
  echo "::error::limit must be an integer from 1 to 100" >&2; exit 1
fi
case "${IN_KIND:-}" in ""|tool|category|comparison|glossary) ;; *)
  echo "::error::kind must be tool, category, comparison or glossary" >&2; exit 1;; esac

body=$(curl -fsS --max-time 30 --get "$BASE/tools" \
  --data-urlencode "q=${IN_QUERY:-}" \
  --data-urlencode "kind=${IN_KIND:-}" \
  --data-urlencode "category=${IN_CATEGORY:-}" \
  --data-urlencode "limit=$LIMIT")

total=$(jq -r '.total' <<<"$body")
count=$(jq -r '.data | length' <<<"$body")
results=$(jq -c '.data' <<<"$body")
first=$(jq -r '.data[0].url // ""' <<<"$body")

out="${GITHUB_OUTPUT:-/dev/stdout}"
{
  echo "total=$total"
  echo "count=$count"
  echo "results=$results"
  echo "first-url=$first"
} >> "$out"

jq -r '.data[] | "\(.name) [\(.kind)] \(.url)"' <<<"$body" >&2
