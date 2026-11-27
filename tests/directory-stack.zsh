#!/usr/bin/env zsh
setopt ERR_EXIT

root=${0:A:h:h}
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
print 'Zsh directory stack tests passed.'
