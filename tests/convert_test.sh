#!/usr/bin/env bash
# Regression test for convert.pl (covers GitHub issue #1 and follow-up fixes)
set -euo pipefail

cd "$(dirname "$0")/.."

input=$(cat <<'EOF'
0.0.0.0 a?b@c[d].com
a=b^c.com
||360.cn^
0.0.0.0 123ads.com
0.doubleclick.net
0.0.0.0 valid-ad.example.com
||Example.COM^
0.0.0.0 commented.example.com  # tracker
a_b.com
@@||allow.example.com^
   0.0.0.0 indented.example.com
::1 ipv6.example.com
||nocaret.example.com
EOF
)

expected=$(cat <<'EOF'
0.0.0.0 0.doubleclick.net
0.0.0.0 123ads.com
0.0.0.0 360.cn
0.0.0.0 commented.example.com
0.0.0.0 example.com
0.0.0.0 indented.example.com
0.0.0.0 ipv6.example.com
0.0.0.0 nocaret.example.com
0.0.0.0 valid-ad.example.com
EOF
)

actual=$(printf '%s\n' "$input" | perl convert.pl)

if [ "$actual" = "$expected" ]; then
    echo "convert.pl regression test: PASS"
else
    echo "convert.pl regression test: FAIL" >&2
    echo "--- expected ---" >&2
    printf '%s\n' "$expected" >&2
    echo "--- actual ---" >&2
    printf '%s\n' "$actual" >&2
    exit 1
fi
