#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/src"
cp src/easy.c "$tmp/src/"
cp MacBook.command "$tmp/"
for file in install.sh src/to-work.sh; do
    sed 's|/opt/homebrew/bin/m1ddc|m1ddc|g' "$file" > "$tmp/$file"
done
export PATH="$tmp:$PATH"
cd "$tmp"
cat > m1ddc <<'MOCK'
#!/bin/bash
case "$1" in
 display) echo '[1] Mi monitor (test)' ;;
 get) echo "${INPUT:-15}" ;;
 set) echo "$3" >> "$RESULTS" ;;
esac
MOCK
chmod +x m1ddc
export RESULTS="$tmp/changes"
bash install.sh check
if INPUT=17 bash install.sh check 2>/dev/null; then exit 1; fi
test ! -f changes
m1ddc display list > src/display.local
bash src/to-work.sh
test "$(cat changes)" = 17
if INPUT=17 bash src/to-work.sh; then exit 1; fi
echo other > src/display.local
if bash src/to-work.sh; then exit 1; fi
m1ddc(){ "$tmp/m1ddc" "$@"; }
i=0
hidutil(){ case "$i" in 0|3) echo "Bluetooth Low Energy MX Keys S";; *) echo other;; esac; }
sleep(){ i=$((i+1)); if (( i==4 )); then exit 0; fi; }
(source ./MacBook.command) <<< test
test "$(cat changes)" = 17
(export INPUT=17; source ./MacBook.command) <<< auto
test "$(cat changes)" = "$(printf '17\n15')"
echo "Passed"
