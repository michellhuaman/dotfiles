# ~/.bashrc

[[ $- != *i* ]] && return
[ -f /etc/bashrc ] && . /etc/bashrc

HISTSIZE=100000
HISTFILESIZE=100000
HISTTIMEFORMAT="%F %T "
HISTCONTROL=ignoreboth
shopt -s histappend

alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias l='ls -lah --group-directories-first'
command -v vim >/dev/null && alias v='vim' || alias v='vi'
alias del='trash-put'                  # needs trash-cli
alias c='clear'
alias off='systemctl poweroff'
alias rb='systemctl reboot'
alias zz='systemctl suspend'
alias da='date "+%Y-%m-%d %A %T %Z"'
alias update-fw='sudo fwupdmgr refresh && sudo fwupdmgr update'

update() {
  if command -v dnf >/dev/null; then
    sudo dnf upgrade --refresh
  elif command -v paru >/dev/null; then
    paru
  else
    sudo pacman -Syu
  fi

  if command -v flatpak >/dev/null; then
    flatpak update
    flatpak uninstall --unused
  fi
}

if command -v starship >/dev/null; then
  eval "$(starship init bash)"
else
  PS1='\n\[\e[34m\]\w\[\e[0m\]\n\[\e[$(($? ? 31 : 35))m\]❯\[\e[0m\] '
fi
