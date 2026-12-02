#!/bin/sh
# TMPDIR is one case directory under the runner's unique, automatically cleaned run root.
set -eu
compiler=$1
library=$(cd "$2" && pwd -P)
run=$(dirname "$3")
fixture=$run/template-consumer
cache=$library/.trn/test-consumer-build
mkdir -p "$cache/consumer"

# Serialize builders across runs, never readers. Every suite gets its own immutable copy.
exec 9<"$cache"
flock -x 9
if [ ! -f "$fixture" ]; then
    for pkg in . consumer; do
        if [ ! -L "$cache/$pkg/src" ]; then ln -s "$library/$pkg/src" "$cache/$pkg/src"; fi
        cp "$library/$pkg/package.toml" "$cache/$pkg/package.toml"
    done
    # Let the compiler decide freshness; do not introduce a second source/toolchain key.
    binary=$("$compiler" build "$cache/consumer/package.toml" 2>"$run/template-consumer.log") || {
        cat "$run/template-consumer.log" >&2; exit 1;
    }
    cat "$run/template-consumer.log" >&2
    if grep -qi warning "$run/template-consumer.log"; then exit 1; fi
    cp "$binary" "$fixture.tmp"
    mv "$fixture.tmp" "$fixture"
fi
printf '%s\n' "$fixture"
