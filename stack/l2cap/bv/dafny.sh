#!/bin/bash

set -euo pipefail

output_gen="$1" ; shift
output_fail="$1" ; shift

function get_stat () {
    if [[ -e "$1" ]] ; then
        stat -c %Y "$1"
    else
        echo 0
    fi
}

declare -i mtime0=$(get_stat "$output_gen")

declare -i err=0
dafny translate cpp --allow-warnings --unicode-char false --output "$output_gen" "$@" || err=$?

declare -i mtime1=$(get_stat "$output_gen")

if ((err == 0)); then
    if [[ -f "$output_fail" ]] ; then
        rm "$output_fail"
        echo "Removed the textual form of partial target program $(basename $output_fail)" >&2
    fi
else
    if (( mtime0 < mtime1 )); then
        mv "$output_gen" "$output_fail"
        echo "Moved textual form of partial target program to $(basename $output_fail)" >&2
    fi
    exit $err
fi
