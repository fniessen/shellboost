#!/usr/bin/env bash
set -e

root=$(builtin cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
tmp=$(mktemp -d)
cleanup() {
    builtin cd /
    rm -- "$tmp/file"
    rmdir -- "$tmp/space \$name"
    local i
    for ((i=0; i<12; i++)); do
        rmdir -- "$tmp/$i"
    done
    rmdir -- "$tmp"
}
trap cleanup EXIT

mkdir -- "$tmp/space \$name"
: > "$tmp/file"
for ((i=0; i<12; i++)); do
    mkdir -- "$tmp/$i"
done

# Readline bindings are not available in a non-interactive shell.
bind() { :; }
# shellcheck disable=SC1091
source "$root/bin/rc-bash-specific-settings-shellboost"

assert_stack() {
    local -a actual=("${DIRSTACK[@]}")
    local i
    if (( ${#actual[@]} != $# )); then
        printf 'Unexpected stack length: %s\n' "${#actual[@]}" >&2
        exit 1
    fi
    for ((i=0; i<${#actual[@]}; i++)); do
        if [[ ${actual[$i]} != "$1" ]]; then
            printf 'Unexpected stack entry %s: %s (expected %s)\n' "$i" "${actual[$i]}" "$1" >&2
            exit 1
        fi
        shift
    done
}

builtin cd -- "$tmp"
dirs -c
cd "$tmp/0"
assert_stack "$tmp/0" "$tmp"
cd "$tmp/space \$name"
cd "$tmp/1"
assert_stack "$tmp/1" "$tmp/space \$name" "$tmp/0" "$tmp"
cd1
assert_stack "$tmp/space \$name" "$tmp/1" "$tmp/0" "$tmp"
cd2
assert_stack "$tmp/0" "$tmp/space \$name" "$tmp/1" "$tmp"
cd "$tmp/1"
assert_stack "$tmp/1" "$tmp/0" "$tmp/space \$name" "$tmp"
cd .
assert_stack "$tmp/1" "$tmp/0" "$tmp/space \$name" "$tmp"
jumpd 0002
assert_stack "$tmp/space \$name" "$tmp/1" "$tmp/0" "$tmp"

status=0
jumpd invalid 2>/dev/null || status=$?
[[ $status == 64 ]]
status=0
jumpd 999999999999999999999 2>/dev/null || status=$?
[[ $status == 65 ]]
status=0
cd "$tmp/missing" 2>/dev/null || status=$?
[[ $status == 2 ]]
assert_stack "$tmp/space \$name" "$tmp/1" "$tmp/0" "$tmp"

assert_cd_diagnostic() {
    local native actual status=0
    native=$(builtin cd "$@" 2>&1) || :
    actual=$(cd "$@" 2>&1) || status=$?
    if [[ $status != 2 || ${actual##*: cd: } != "${native##*: cd: }" ]]; then
        printf 'Expected native cd diagnostic; got: %s\n' "$actual" >&2
        exit 1
    fi
}

assert_cd_diagnostic "$tmp/missing"
assert_cd_diagnostic "$tmp/file"
assert_cd_diagnostic "$tmp/0" "$tmp/1"
assert_stack "$tmp/space \$name" "$tmp/1" "$tmp/0" "$tmp"

rmdir -- "$tmp/0"
status=0
cd2 2>/dev/null || status=$?
[[ $status == 71 ]]
mkdir -- "$tmp/0"
assert_stack "$tmp/space \$name" "$tmp/1" "$tmp/0" "$tmp"

for ((i=0; i<12; i++)); do
    cd "$tmp/$i"
done
assert_stack "$tmp/11" "$tmp/10" "$tmp/9" "$tmp/8" "$tmp/7" \
    "$tmp/6" "$tmp/5" "$tmp/4" "$tmp/3" "$tmp/2"
cd1
assert_stack "$tmp/10" "$tmp/11" "$tmp/9" "$tmp/8" "$tmp/7" \
    "$tmp/6" "$tmp/5" "$tmp/4" "$tmp/3" "$tmp/2"

export DIRSTACKSIZE=1
cd "$tmp/0"
assert_stack "$tmp/0"
printf 'Directory stack tests passed.\n'
