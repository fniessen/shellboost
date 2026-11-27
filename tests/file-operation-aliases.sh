#!/usr/bin/env bash
# The aliases add -i, so these commands read confirmation from stdin.
# shellcheck disable=SC2217
set -e

if [[ -n ${BASH_VERSION:-} ]]; then
    shopt -s expand_aliases
fi
root=$(builtin cd -- "$(dirname -- "$0")/.." && pwd)

tmp=$(mktemp -d)
cleanup() {
    command rm -f -- "$tmp/source" "$tmp/destination"
    rmdir -- "$tmp"
}
trap cleanup EXIT

# shellcheck disable=SC1091
source "$root/bin/rc-common-settings-shellboost"

printf 'source\n' > "$tmp/source"
printf 'destination\n' > "$tmp/destination"

cp "$tmp/source" "$tmp/destination" <<< 'n'
[[ $(<"$tmp/destination") == destination ]]
mv "$tmp/source" "$tmp/destination" <<< 'n'
[[ -f "$tmp/source" && $(<"$tmp/destination") == destination ]]
rm "$tmp/destination" <<< 'n'
[[ -f "$tmp/destination" ]]

cp "$tmp/source" "$tmp/destination" <<< 'y'
[[ $(<"$tmp/destination") == source ]]
mv "$tmp/source" "$tmp/destination" <<< 'y'
[[ ! -e "$tmp/source" && $(<"$tmp/destination") == source ]]
rm "$tmp/destination" <<< 'y'
[[ ! -e "$tmp/destination" ]]

printf 'File operation alias tests passed.\n'
