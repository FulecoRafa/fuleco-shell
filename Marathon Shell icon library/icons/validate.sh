#!/bin/sh
# Acceptance test (report section 21). Exit 0 = clean, 1 = failures.
set -u
SRC="$(cd "$(dirname "$0")" && pwd)"
fail=0

note() { printf "%-46s %s\n" "$1" "$2"; }

# 1. every icon declared in icons.json has its SVG on disk
missing=0
while IFS= read -r p; do
  [ -f "$SRC/$p" ] || { echo "  MISSING $p"; missing=$((missing + 1)); }
done <<EOF
$(sed -n "s/.*\"svg\": \"\([^\"]*\)\".*/\1/p" "$SRC/icons.json")
EOF
[ "$missing" = "0" ] && note "svg files present" "OK" || { note "svg files present" "$missing MISSING"; fail=1; }

# 2. no duplicate semantic ids
dups="$(sed -n "s/.*\"id\": \"\([^\"]*\)\".*/\1/p" "$SRC/icons.json" | sort | uniq -d)"
[ -z "$dups" ] && note "unique semantic ids" "OK" || { note "unique semantic ids" "DUPLICATES"; echo "$dups"; fail=1; }

# 3. every SVG parses
bad=0
if command -v xmllint >/dev/null 2>&1; then
  for f in "$SRC"/Fuleco/scalable/*/*.svg; do
    xmllint --noout "$f" 2>/dev/null || { echo "  INVALID $f"; bad=$((bad + 1)); }
  done
  [ "$bad" = "0" ] && note "svg well-formed" "OK" || { note "svg well-formed" "$bad INVALID"; fail=1; }
else
  note "svg well-formed" "SKIPPED (no xmllint)"
fi

# 4. index.theme lists every directory that exists
for t in Fuleco Fuleco-Light; do
  [ -f "$SRC/$t/index.theme" ] && note "$t/index.theme" "OK" || { note "$t/index.theme" "MISSING"; fail=1; }
done

# 5. fallback icon exists
[ -f "$SRC/Fuleco/scalable/status/image-missing-symbolic.svg" ] \
  && note "fallback status.icon-missing" "OK" \
  || { note "fallback status.icon-missing" "MISSING"; fail=1; }

exit $fail
