#!/bin/sh
# Write every composed page from its query: each row of composed_pages names a page and the named query whose
# md column is that page, in order (docs/composed/README.md lists them). Run from the base's top after a change
# to the rows; CI runs it after tad render and fails when a page differs from what its query writes.
set -eu
cd "$(dirname "$0")/.."
tad sql "SELECT page, query FROM composed_pages ORDER BY page" --format csv | tail -n +2 |
while IFS=, read -r page query; do
	mkdir -p "$(dirname "$page")"
	tad q "$query" --format json | jq -r '.[].md' > "$page.tmp"
	mv "$page.tmp" "$page"
done
