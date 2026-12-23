# ~/.bash_profile

case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) export PATH="$HOME/.local/bin:$PATH" ;;
esac

export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="$HOME/.cache"

command -v vim >/dev/null && export EDITOR=vim || export EDITOR=vi
export VISUAL="$EDITOR"

# Bitwarden SSH agent (keeps a forwarded agent over SSH)
if [ -z "$SSH_CONNECTION" ] && [ -d "$HOME/.var/app/com.bitwarden.desktop" ]; then
  export SSH_AUTH_SOCK="$HOME/.var/app/com.bitwarden.desktop/data/.bitwarden-ssh-agent.sock"
fi

# Colored man pages
export MANROFFOPT="-c"
export MANPAGER="less -R --use-color -Dd+r -Du+b"

[ -f ~/.bashrc ] && . ~/.bashrc

# Autostart Sway on the first console (kmscon or classic)
if [[ $- == *i* && -z $WAYLAND_DISPLAY$DISPLAY$SSH_CONNECTION$TMUX \
      && $(</sys/class/tty/tty0/active) == tty1 ]]; then
  if [[ $(tty) == /dev/pts/* ]]; then
    kmscon-launch-gui sway && exit    # kmscon (Fedora 45)
  else
    sway && exit                      # classic console
  fi
fi
