# .bashrc

# Stop here if not running interactively. Environment variables belong in
# .bash_profile, since non-interactive login shells stop here.
[[ $- != *i* ]] && return

#######################################################
# EXPORTS
#######################################################

# Expand the history size
HISTFILESIZE=100000
HISTSIZE=100000

# Add timestamp to the history
HISTTIMEFORMAT="%F %T "

# Don't put duplicate lines in the history and do not add lines that start with a space
HISTCONTROL=ignoreboth:erasedups

# Check the window size after each command and, if necessary, update the values of LINES and COLUMNS
shopt -s checkwinsize

# Causes bash to append to history instead of overwriting it so if you start a new terminal, you have old session history
shopt -s histappend

# Save each command to the history file right away, not only when the shell exits.
# Must come before Starship's init, which moves it to STARSHIP_PROMPT_COMMAND and
# runs it after reading the command's exit status. Skipped when re-sourcing this file.
if [[ "${PROMPT_COMMAND[*]:-} ${STARSHIP_PROMPT_COMMAND:-}" != *"history -a"* ]]; then
  PROMPT_COMMAND="history -a${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
fi

# Tab completion (needs the bash-completion package). Arch's /etc/bash.bashrc
# normally loads it already; this only covers shells that skipped that file.
if ! shopt -oq posix && [ -z "${BASH_COMPLETION_VERSINFO:-}" ] \
  && [ -f /usr/share/bash-completion/bash_completion ]; then
  . /usr/share/bash-completion/bash_completion
fi

# Colors for ls and grep
if command -v dircolors >/dev/null 2>&1; then
  eval "$(dircolors -b)"
fi

#######################################################
# DISTRO DETECTION
#######################################################

# Detect the distro family from /etc/os-release (ID and ID_LIKE cover derivatives,
# e.g. CachyOS reports ID=cachyos, ID_LIKE=arch)
DISTRO_FAMILY="unknown"
if [ -r /etc/os-release ]; then
  . /etc/os-release
  case " $ID $ID_LIKE " in
    *" arch "*)                  DISTRO_FAMILY="arch" ;;
    *" debian "*|*" ubuntu "*)   DISTRO_FAMILY="debian" ;;
    *" fedora "*|*" rhel "*)     DISTRO_FAMILY="fedora" ;;
    *" suse "*)                  DISTRO_FAMILY="suse" ;;
  esac
  # os-release dumps variables into the shell; clean them up
  unset ID ID_LIKE NAME VERSION VERSION_ID PRETTY_NAME
fi
export DISTRO_FAMILY

#######################################################
# ALIASES
#######################################################
# Precede the command with a \ to bypass an alias

alias ls="ls --color=auto"
alias grep="grep --color=auto"
alias c="clear"
alias off='systemctl poweroff'
alias rb='systemctl reboot'
alias zz='systemctl suspend'
alias da='date "+%Y-%m-%d %A %T %Z"'

if command -v eza >/dev/null 2>&1; then
	alias l='eza -la --color=auto --group-directories-first'
else
	alias l='ls -lah --color=auto --group-directories-first'
fi

if command -v nvim >/dev/null 2>&1; then
  	alias v='nvim'
elif command -v vim >/dev/null 2>&1; then
	alias v='vim'
else
	alias v='vi'
fi

if command -v trash-put >/dev/null 2>&1; then
	alias del='trash-put'
elif command -v trash >/dev/null 2>&1; then
	alias del='trash -v'
else
	alias del='rm -i'
fi

if command -v fwupdmgr >/dev/null 2>&1; then
	alias update-fw='sudo fwupdmgr refresh && sudo fwupdmgr update'
fi

#######################################################
# FUNCTIONS
#######################################################

# System update (native package manager for the detected distro, then AUR,
# Flatpak and Snap if present)
# Remove any old 'update' alias first so re-sourcing this file doesn't break the function
unalias update 2>/dev/null
update() {
  local status=0

  case "$DISTRO_FAMILY" in
    arch)   sudo pacman -Syu || return 1 ;;
    debian) sudo apt update && sudo apt upgrade || return 1 ;;
    fedora) sudo dnf upgrade || return 1 ;;
    suse)   sudo zypper dup || return 1 ;;
    *)      echo "update: unsupported distro" >&2; return 1 ;;
  esac

  # AUR packages (Arch only), with whichever helper is installed
  if [ "$DISTRO_FAMILY" = "arch" ]; then
    if command -v paru >/dev/null 2>&1; then
      paru -Sua || status=1
    elif command -v yay >/dev/null 2>&1; then
      yay -Sua || status=1
    fi
  fi

  # Update Flatpak apps if Flatpak is installed, then remove the runtimes
  # that no installed app needs any more
  if command -v flatpak >/dev/null 2>&1; then
    flatpak update || status=1
    flatpak uninstall --unused || status=1
  fi

  # Update Snap packages if snapd is installed
  if command -v snap >/dev/null 2>&1; then
    sudo snap refresh || status=1
  fi

  # Arch replaces the kernel in place: once the running kernel's modules are
  # gone, new hardware/modules can't load until a reboot.
  if [ "$DISTRO_FAMILY" = "arch" ] && [ ! -d "/usr/lib/modules/$(uname -r)" ]; then
    echo "update: the kernel was updated, reboot to finish the update"
  fi

  return "$status"
}

# Safely eject a USB drive: usbeject sdb (or sdb1, or /dev/sdb)
usbeject() {
  if [ -z "$1" ]; then
    echo "Usage: usbeject <device>   e.g. usbeject sdb" >&2
    return 1
  fi

  local dev="/dev/${1#/dev/}"
  if [ ! -b "$dev" ]; then
    echo "Error: $dev is not a valid device. Check with lsblk." >&2
    return 1
  fi

  # If a partition was given (sdb1), switch to the whole drive (sdb)
  local parent
  parent=$(lsblk -dno PKNAME "$dev")
  [ -n "$parent" ] && dev="/dev/$parent"

  # Refuse internal disks, so a typo can't power off an NVMe or SATA drive
  if [ "$(lsblk -dno TRAN "$dev")" != "usb" ]; then
    echo "Error: $dev is not a USB drive." >&2
    return 1
  fi

  # Unmount every mounted partition on the drive
  local part
  for part in $(lsblk -lnpo NAME,MOUNTPOINT "$dev" | awk '$2 != "" {print $1}'); do
    udisksctl unmount -b "$part" || return 1
  done

  udisksctl power-off -b "$dev" && echo "$dev is safe to remove."
}

#######################################################
# PROMPT
#######################################################

# Starship prompt with minimal Bash fallback
if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
else
    __prompt() {
        local exit_code=$?

        PS1='\n\[\e[34m\]\w\[\e[0m\]\n'

        if (( exit_code == 0 )); then
            PS1+='\[\e[35m\]❯\[\e[0m\] '
        else
            PS1+='\[\e[31m\]❯\[\e[0m\] '
        fi
    }

    # Run __prompt first (it needs the last exit code), keep history -a,
    # and don't add it twice when re-sourcing
    [[ $PROMPT_COMMAND == *__prompt* ]] || PROMPT_COMMAND="__prompt${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
fi
