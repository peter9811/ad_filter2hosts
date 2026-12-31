#!/bin/bash
set -euo pipefail

echo "Starting ad_filter2hosts conversion..."
echo "--------------------------------------"

workdir="$(mktemp -d)"
trap 'rm -rf "$workdir"' EXIT

ads_txt="$workdir/ads.txt"
ads_parsed="$workdir/ads_parsed.txt"
download="$workdir/download.txt"

# Create a temporary file for downloaded content
: >"$ads_txt"

# Download each source, skipping blank lines and comments (# or //).
# A failing source is reported but does not abort the whole run.
while IFS= read -r source || [ -n "$source" ]; do
    case "$source" in
        ''|\#*|//*) continue ;;
    esac
    echo "Downloading: $source"
    if curl --fail --location --silent "$source" -o "$download"; then
        cat "$download" >>"$ads_txt"
    else
        echo "WARNING: failed to download: $source" >&2
    fi
    echo -e "\t$(wc -l <"$ads_txt" | tr -d ' ') lines downloaded so far"
done <filter_list.lst

echo -e "\nFiltering non-url content..."
perl convert.pl "$ads_txt" >"$ads_parsed"
echo -e "\t$(wc -l <"$ads_parsed" | tr -d ' ') lines after parsing"

echo -e "\nRemoving duplicates..."
# LC_ALL=C keeps sorting byte-order deterministic across environments.
# Write atomically: sort into a temp file, then move it into place
LC_ALL=C sort -u "$ads_parsed" >"$workdir/hosts_filtered.txt"
mv "$workdir/hosts_filtered.txt" hosts_filtered.txt
echo -e "\t$(wc -l <hosts_filtered.txt | tr -d ' ') lines after deduping"

echo -e "\nDone! Final hosts file saved as hosts_filtered.txt"
echo "--------------------------------------"
