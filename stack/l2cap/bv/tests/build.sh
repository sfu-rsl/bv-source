#!/bin/bash

set -euo pipefail

if [[ ! -v BLUEVERI_VERBOSE ]] ; then
    BLUEVERI_VERBOSE=false
fi

if [[ ! -v BLUEVERI_DEBUG ]] ; then
    BLUEVERI_DEBUG=false
fi

if eval $BLUEVERI_DEBUG ; then
    set -x
fi

if [[ ! -v BLUEVERI_UPDATE_DIFF ]] ; then
    BLUEVERI_UPDATE_DIFF=false
fi

if [[ ! -v BLUEVERI_CXX ]] ; then
    BLUEVERI_CXX=clang++
fi

if [[ "$#" -le 2 ]]; then
    echo "Error: not enough arguments" >&2
    exit 1
fi

root_dir="$1"; shift

out_dir="$1"; shift

if [[ ! -d "$out_dir" ]] || [[ -n "$(ls -A "$out_dir")" ]]; then
    echo "Error: not an empty directory" >&2
    exit 1
fi

dfy="$1"; shift

if [[ ! -f "$dfy" ]] || [[ $dfy != *.dfy ]]; then
    echo "Error: incorrect file extension" >&2
    exit 1
fi

base_dfy=$(basename "$dfy" .dfy)

function format_clang_output() {
    echo "$1" | grep 'error:' | while read msg
    do
        if [[ "$msg" == clang* ]]; then
            echo "$msg" | cut -d ':' -f 3-
        else
            echo "$msg" | cut -d ':' -f 5-
        fi
    done | sort -u
}

function format_dfy_output() {
    echo "$1"
}


cmd_status=0
cmd_output=""

function exec_cmd() {
    cmd_status=0
    cmd_output="$("$@" 2>&1)" || cmd_status=$?
    if eval $BLUEVERI_VERBOSE && ! [[ -z "$cmd_output" ]]; then
        echo "$cmd_output" >&2
    fi
}

function echo_err() {
    echo "Test error '$base_dfy': $@" >&2
}

function exec_diff() {
    success_msg="$1"; shift
    
    if eval $BLUEVERI_DEBUG ; then
        set +x
        exec_cmd "$@"
        set -x
    else
        exec_cmd "$@"
    fi
    cmd_status2="$cmd_status"
    cmd_output2="$cmd_output"
    
    if [[ "$cmd_status2" -eq 0 ]] ; then
        fic_err="$(dirname "$dfy")/${base_dfy}.err.txt"
        exec_cmd diff <(echo "$cmd_output2") "$fic_err"
        cmd_status3="$cmd_status"
        cmd_output3="$cmd_output"
    
        if [[ "$cmd_status3" -eq 0 ]] ; then
            echo "Test success '$base_dfy': $success_msg" >&2
        else
            if eval $BLUEVERI_UPDATE_DIFF ; then
                echo "$cmd_output2" > "$fic_err"
            fi
            echo_err "not expecting different error messages"
            exit $cmd_status3
        fi
    else
        echo_err "unable to find error messages"
        exit $cmd_status2
    fi
}

exec_cmd $root_dir/../dafny.sh "$out_dir/generated.cpp" "$out_dir/generated_partial.cpp" --include-runtime "$dfy"
cmd_status0="$cmd_status"
cmd_output0="$cmd_output"

if [[ "$cmd_status0" -eq 0 ]] ; then
    echo 'int main() {}' >> "$out_dir/generated.cpp"
    exec_cmd "$BLUEVERI_CXX" -Werror -Wall -std=c++17 -fno-exceptions "$out_dir/generated.cpp" -o "$out_dir/bin"
    cmd_status1="$cmd_status"
    cmd_output1="$cmd_output"
    
    if [[ "$cmd_status1" -eq 0 ]] ; then
        echo_err "success of the extraction test with Dafny version $(dafny --version), while it used to fail with different versions"
        # Note: If the success is legitimate, then the test can now be removed from the `fail` category, and the necessary feature be used inside the original Dafny source
        exit 1
    else
        exec_diff "compilation failed (code: $cmd_status1)" format_clang_output "$cmd_output1"
    fi
else
    echo "$cmd_output0" > "$out_dir/generation_failed.txt"

    exec_cmd dafny verify "$dfy"
    cmd_status1="$cmd_status"
    cmd_output1="$cmd_output"
    
    if [[ "$cmd_status1" -eq 0 ]] ; then
        exec_diff "extraction failed (code: $cmd_status0)" format_dfy_output "$cmd_output0"
    else
        echo_err "failed to build the original source prior to testing the extraction"
        exit $cmd_status1
    fi
fi
