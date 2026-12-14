#!/bin/sh
# Test of scripts/tracked-files.sh (part of make check): a file that names a private place is
# refused, and the address of the project page, which holds the publisher's name on purpose, is
# not. Each case is a small repository of its own in the system's temporary folder, so the test
# does not depend on what this repository tracks.
set -eu

root="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
cases=0
failed=0

# The names are put together here so that this file does not hold the names it checks for.
publisher="blue""rival"
page="https://$publisher.com/oss/splicefs"

# $1 case name, $2 the exit status wanted, $3 the text of the one tracked file.
check() {
    cases=$((cases + 1))
    repo="$work/$cases"
    git init -q "$repo"
    printf '%s\n' "$3" > "$repo/notes"
    git -C "$repo" add notes
    status=0
    output="$(cd "$repo" && sh "$root/scripts/tracked-files.sh" 2>&1)" || status=$?
    if [ "$status" -ne "$2" ]; then
        printf 'FAIL %s: status %s, wanted %s\n     %s\n' "$1" "$status" "$2" "$output"
        failed=$((failed + 1))
    else
        echo "ok   $1"
    fi
}

check "a plain file passes" 0 "plain text"
check "a private name is refused" 1 "text with $publisher inside"
check "the address of the project page passes" 0 "see $page#install and $page."
check "a private name beside the address is refused" 1 "see $page, built on $publisher"
check "another address of the publisher is refused" 1 "see https://$publisher.com/about"

[ "$failed" -eq 0 ] || { echo "$failed check(s) failed"; exit 1; }
