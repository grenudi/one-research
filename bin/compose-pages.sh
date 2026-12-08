#!/bin/sh
# Write every composed page from its query: each row of composed_pages names a page and the named query whose
# md column is that page, in order (docs/composed/README.md lists them); a row with a param asks its query with
# --of PARAM (one query, many pages of a kind: concepts/). Run from the base's top after a change to the rows; CI
# runs it after tad render and fails when a page differs from what its query writes.
set -eu
cd "$(dirname "$0")/.."
tad sql "SELECT page, query, coalesce(param, '') FROM composed_pages ORDER BY page" --format csv | tail -n +2 |
while IFS=, read -r page query param; do
	mkdir -p "$(dirname "$page")"
	if [ -n "$param" ]; then
		tad q "$query" --of "$param" --format json | jq -r '.[].md' > "$page.tmp"
	else
		tad q "$query" --format json | jq -r '.[].md' > "$page.tmp"
	fi
	mv "$page.tmp" "$page"
done
