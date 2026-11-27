#!/usr/bin/env zsh
setopt ERR_EXIT

root=${0:A:h:h}
hook_calls=0
chpwd() { hook_calls=$((hook_calls + 1)); }
source "$root/bin/rc-zsh-specific-settings-shellboost"

check_navigation() {
  cd /
  dirs -c
  cd /tmp
  cd /usr
  cd /var
  cd /etc
  cd /usr/bin

  [[ $(dirs -v | awk '$1 == 4 { print $2 }') == /tmp ]]
  if [[ $1 == numeric ]]; then
    4
  else
    cd4
  fi
  [[ $PWD == /tmp ]]
  1
  [[ $PWD == /usr/bin ]]
  cd2
  [[ $PWD == /etc ]]
  if cd9 2>/dev/null; then
    print -u2 'Expected cd9 to fail for a missing stack entry.'
    return 1
  fi
}

unsetopt PUSHD_MINUS
check_navigation named
check_navigation numeric
setopt PUSHD_MINUS
check_navigation named
check_navigation numeric

tmp=$(mktemp -d)
tmp=${tmp:A}
cleanup() {
  cd /
  rm -- "$tmp/link one" "$tmp/link[*]"
  local i
  for ((i=0; i<9; i++)); do
    rmdir -- "$tmp/dir$i"
  done
  rmdir -- "$tmp"
}
trap cleanup EXIT

for ((i=0; i<9; i++)); do
  mkdir -- "$tmp/dir$i"
done
ln -s -- "$tmp/dir0" "$tmp/link one"
ln -s -- "$tmp/dir0" "$tmp/link[*]"

cd "$tmp"
dirs -c
cd "$tmp/link one"
cd "$tmp/dir1"
cd "$tmp/link[*]"
[[ $PWD == "$tmp/link[*]" ]]
[[ ${#dirstack} == 2 && $dirstack[1] == "$tmp/dir1" && $dirstack[2] == "$tmp" ]]
cd1
[[ $PWD == "$tmp/dir1" && $dirstack[1] == "$tmp/link[*]" ]]
cd1
[[ $PWD == "$tmp/link[*]" && $dirstack[1] == "$tmp/dir1" ]]

cd "$tmp"
dirs -c
for ((i=0; i<9; i++)); do
  cd "$tmp/dir$i"
done
cd "$tmp/link one"
[[ ${#dirstack} == 9 && $dirstack[1] == "$tmp/dir8" && $dirstack[9] == "$tmp" ]]
[[ $hook_calls -gt 0 ]]
print 'Zsh directory stack tests passed.'
