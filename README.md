# ad_filter2hosts

Convert various filter formats (DNS, ABP, uBlock Origin, AdBlock) to hosts list with 0.0.0.0 IP

## Overview

This tool converts domain filter lists from various formats to a unified hosts file format with 0.0.0.0 IP addresses. It supports:

- Standard hosts files
- AdBlock/uBlock style domain filters (`||domain.com^`)
- Simple domain lists
- Comment and non-domain lines are automatically filtered out

## Usage

1. Add your filter sources to `filter_list.lst`
2. Run `./ad_filter2hosts.sh`
3. The resulting hosts file will be saved as `hosts_filtered.txt`

`filter_list.lst` holds one source URL per line; blank lines and comments (`#` or `//`) are ignored.

> On Windows, run the script from a bash environment such as WSL or Git Bash.

## Automated Updates

A GitHub Actions workflow automatically updates the hosts file daily. The latest version is always available in this repository as `hosts_filtered.txt`.

- The workflow runs daily at midnight UTC
- It can also be triggered manually from the Actions tab
- Statistics about the hosts file are available in `hosts_info.md`

## Behavior Notes

- Domains are matched and stored in lowercase, so `Example.COM` and `example.com` are treated as the same entry.
- `||example.com^` blocks the exact host `example.com` only, not its subdomains (a hosts file cannot express wildcard or subdomain rules).
- Path-based rules such as `||example.com/ads/*` and allowlist rules such as `@@||example.com^` are ignored, since a hosts file has no concept of paths or exceptions.
- Only syntactically valid hostnames are kept; entries with underscores, empty labels, or leading/trailing hyphens are dropped.

## Regression Tests

Run `bash tests/convert_test.sh` (or just `perl convert.pl` with the fixture piped in) to verify the conversion rules.

## Default Filter Sources

The tool comes pre-configured with these filter sources:

- Energized Protection (Spark, Blu)
- EasyList (EasyList, EasyPrivacy, Fanboy Annoyance)
- Peter Lowe's Ad and tracking server list
- Steven Black's hosts
- AdGuard DNS filter (AdGuard DNS filter and FiltersRegistry DNS filter)
- Disconnect.me (malvertising, ad, tracking)

You can customize the sources by editing the `filter_list.lst` file.
