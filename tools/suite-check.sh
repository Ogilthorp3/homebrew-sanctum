#!/bin/bash
# suite-check.sh: does a published Rust suite run on this macOS?
#
#   tools/suite-check.sh rust-vN.N.N [FOLDER]
#
# The suite is packed on 1 Mac with a new macOS. A mistake in that build can make programs that
# only start on that macOS, and nobody sees it on the Mac that built them. So GitHub runs this
# script on the oldest macOS that we promise, and on the one after it:
#
#   1. The archive and its files are the ones that SHA256SUMS.txt names.
#   2. Each program is signed by our team, is built for this macOS or an older one, and starts.
#   3. This macOS loads the GPU file and makes a kernel from it.
#   4. The brain answers a question, with a very small model of the family that Sanctum uses.
#
# Run it on a Mac that you can throw away. It starts every program of the suite.
# Exit 0: all of this is true. Exit 1: at least 1 line says FAIL. Exit 2: wrong use.
set -uo pipefail

TAG="${1:-}"
[[ "$TAG" =~ ^rust-v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "usage: $0 rust-vN.N.N [FOLDER]" >&2; exit 2; }
W="${2:-$(mktemp -d)}"
HERE="$(cd "$(dirname "$0")" && pwd)"
FROM="https://github.com/sanctum-haus/homebrew-sanctum/releases/download/$TAG"
ARCHIVE="sanctum-rust-suite-arm64.tar.gz"
TEAM="GJ994MN2YF"
MODEL="mlx-community/Qwen3.5-0.8B-4bit"
REVISION="da28692b5f139cb0ec58a356b437486b7dac7462"
WEIGHTS="f5a0d9dd3efa73510542a8023d610ff26be2b4b020d181cfc4bedaa1fcc5dd9e"
PORT=18337
MACOS="$(sw_vers -productVersion)"
bad=0

ok() { echo "  ok    $*"; }
no() { echo "  FAIL  $*"; bad=$((bad + 1)); }
get() { curl -fsSL --retry 3 -o "$2" "$1"; }
fits() { [ "$(printf '%s\n%s\n' "$1" "$MACOS" | sort -V | tail -1)" = "$MACOS" ]; }   # built for this macOS or older

# starts PROGRAM: it may end by itself, or it may still run after 10 seconds. A program that this
# macOS cannot start dies at once with a signal, and says which part is missing.
starts() {
    local log="$W/logs/${1##*/}.txt" pid rc
    HOME="$W/home" "$1" --version > "$log" 2>&1 < /dev/null &
    pid=$!
    for _ in $(seq 1 20); do
        kill -0 "$pid" 2>/dev/null || break
        sleep 0.5
    done
    if kill "$pid" 2>/dev/null; then wait "$pid" 2>/dev/null; return 0; fi
    wait "$pid"; rc=$?
    [ "$rc" -lt 128 ] && ! grep -q '^dyld' "$log"
}

mkdir -p "$W/suite" "$W/model" "$W/logs" "$W/home/.sanctum"
echo "$TAG on macOS $MACOS, $(sysctl -n machdep.cpu.brand_string)"

echo "1. The archive"
for f in "$ARCHIVE" SHA256SUMS.txt; do
    get "$FROM/$f" "$W/$f" || { no "$f cannot be downloaded"; exit 1; }
done
( cd "$W" && sed -n 1p SHA256SUMS.txt | shasum -a 256 -c --status ) || { no "the archive is not the one in SHA256SUMS.txt"; exit 1; }
tar -xzf "$W/$ARCHIVE" -C "$W/suite" || { no "the archive cannot be unpacked"; exit 1; }
if ( cd "$W/suite" && sed 1d ../SHA256SUMS.txt | shasum -a 256 -c --status ); then
    ok "the archive and its $(sed 1d "$W/SHA256SUMS.txt" | wc -l | tr -d ' ') files match SHA256SUMS.txt"
else
    no "a file in the archive does not match SHA256SUMS.txt"
fi

echo "2. The programs"
count=0
for f in "$W/suite"/*; do
    [[ "$(file -b "$f")" == *Mach-O* ]] || continue
    name="${f##*/}"; count=$((count + 1)); before=$bad
    codesign --verify --strict "$f" 2>/dev/null || no "$name: the signature is broken"
    [[ "$(codesign -dvv "$f" 2>&1)" == *$'\n'"TeamIdentifier=$TEAM"$'\n'* ]] || no "$name: not signed by our team"
    floor="$(otool -l "$f" | awk '$1 == "minos" {n = $2} END {print n}')"
    fits "${floor:-999}" || no "$name: needs macOS ${floor:-that it does not name}"
    starts "$f" || no "$name: does not start. $(tail -n 3 "$W/logs/$name.txt" | cut -c1-300)"
    [ "$bad" -ne "$before" ] || ok "$name (for macOS $floor or newer)"
done
[ "$count" -gt 0 ] || no "the archive holds no program"

echo "3. The GPU file"
if swiftc -O -o "$W/load-gpu-file" "$HERE/load-gpu-file.swift" 2> "$W/logs/swiftc.txt"; then
    if said="$("$W/load-gpu-file" "$W/suite/mlx.metallib" 2>&1)"; then ok "$said"; else no "$said"; fi
else
    no "the test program for the GPU file does not compile: $(tail -n 3 "$W/logs/swiftc.txt")"
fi

echo "4. The brain, with $MODEL"
for f in config.json tokenizer.json tokenizer_config.json chat_template.jinja model.safetensors \
    model.safetensors.index.json preprocessor_config.json processor_config.json \
    video_preprocessor_config.json vocab.json; do
    get "https://huggingface.co/$MODEL/resolve/$REVISION/$f" "$W/model/$f" || no "$f of the model cannot be downloaded"
done
echo "$WEIGHTS  $W/model/model.safetensors" | shasum -a 256 -c --status || no "the model is not the one that this test names"
HOME="$W/home" RUST_LOG="sanctum_mlx=info" "$W/suite/sanctum-mlx" --model "$W/model" --port "$PORT" \
    --metal-memory-limit-mb 3000 > "$W/logs/brain.txt" 2>&1 &
brain=$!
for _ in $(seq 1 90); do
    curl -fs -m 2 "http://127.0.0.1:$PORT/health" > /dev/null 2>&1 && break
    kill -0 "$brain" 2>/dev/null || break
    sleep 2
done
curl -s -m 180 "http://127.0.0.1:$PORT/v1/chat/completions" -H 'Content-Type: application/json' \
    -d '{"model":"model","max_tokens":300,"temperature":0,"messages":[{"role":"user","content":"What is the capital of France? Answer with 1 word."}]}' \
    > "$W/logs/answer.json" 2>/dev/null
if grep -q 'Paris' "$W/logs/answer.json"; then
    ok "it answered: $(cut -c1-300 "$W/logs/answer.json")"
else
    no "no answer. $(cut -c1-300 "$W/logs/answer.json")"
    echo "        the last lines of the brain:"
    tail -n 25 "$W/logs/brain.txt" | cut -c1-300 | sed 's/^/        /'
fi
kill "$brain" 2>/dev/null; wait "$brain" 2>/dev/null

echo
if [ "$bad" -eq 0 ]; then echo "$TAG runs on macOS $MACOS"; else echo "$TAG does not run on macOS $MACOS: $bad problem(s)"; exit 1; fi
