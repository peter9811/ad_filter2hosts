#!/bin/bash
set -euo pipefail

echo "Starting ad_filter2hosts conversion..."
echo "--------------------------------------"

workdir="$(mktemp -d)"
trap 'rm -rf "$workdir"' EXIT

ads_txt="$workdir/ads.txt"
ads_parsed="$workdir/ads_parsed.txt"

# Read sources, skipping blank lines and comments (# or //).
sources=()
while IFS= read -r source || [ -n "$source" ]; do
    source="${source%$'\r'}"   # tolerate CRLF line endings
    case "$source" in
        ''|\#*|//*) continue ;;
    esac
    sources+=("$source")
done <filter_list.lst

if [ "${#sources[@]}" -eq 0 ]; then
    echo "ERROR: no filter sources found in filter_list.lst" >&2
    exit 1
fi

# Download every source in parallel (MAX_PARALLEL overrides the default of 8).
# Each download goes to its own file so the merged order stays deterministic,
# and a failing source is reported but does not abort the whole run.
max_parallel="${MAX_PARALLEL:-8}"
: >"$workdir/sources.txt"
for i in "${!sources[@]}"; do
    printf '%s\t%s\n' "$i" "${sources[$i]}" >>"$workdir/sources.txt"
done

echo "Downloading ${#sources[@]} sources (${max_parallel} at a time)..."
export workdir
xargs -P "$max_parallel" -n 2 bash -c '
    n="$1"; src="$2"
    if curl --fail --location --silent "$src" -o "$workdir/dl.$n"; then
        echo "  ok  $src"
    else
        rm -f "$workdir/dl.$n"
        echo "WARNING: failed to download: $src" >&2
    fi
' _ <"$workdir/sources.txt"

# Merge downloads in the original source order (missing files are skipped).
: >"$ads_txt"
for i in "${!sources[@]}"; do
    if [ -f "$workdir/dl.$i" ]; then
        cat "$workdir/dl.$i" >>"$ads_txt"
    fi
done
echo -e "\t$(wc -l <"$ads_txt" | tr -d ' ') lines downloaded"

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
