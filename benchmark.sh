#!/bin/zsh
set -eu
engine=ollama
cd "${0:A:h}"
mkdir -p Reports
prefix=Reports/$engine-${FOLLOWME_TEST:-all}
: > "$prefix.rss"
app="${FOLLOWME_BIN:-FollowMe.app/Contents/MacOS/FollowMe}"
"$app" --benchmark "$PWD/Tests" >"$prefix.tsv" 2>"$prefix.stderr" &
pid=$!
while kill -0 $pid 2>/dev/null; do
 ps -axo pid=,rss=,comm= | awk -v id="$pid" '$1==id {a=$2;next} /[Oo]llama/{o+=$2} END{if(a) print a+0,o+0}' >> "$prefix.rss"
 sleep .2
done
ret=0
wait $pid || ret=$?
cat "$prefix.tsv"
if [[ "$engine" == ollama ]]; then ollama ps > "$prefix.ps" || true; fi
echo "exit=$ret"
exit $ret
