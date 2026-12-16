# .bash_profile

#######################################################
# EXPORTS
#######################################################

# User specific environment
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) PATH="$HOME/.local/bin:$PATH" ;;
esac
export PATH

# Set XDG folders
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="$HOME/.cache"

# Default editor: nvim, else vim, else vi
if command -v nvim >/dev/null 2>&1; then
  export EDITOR="nvim"
  export VISUAL="nvim"
elif command -v vim >/dev/null 2>&1; then
  export EDITOR="vim"
  export VISUAL="vim"
else
  export EDITOR="vi"
  export VISUAL="vi"
fi

# Use Bitwarden's SSH agent (Flatpak), if Bitwarden is installed. Set here, in
# the login shell the session starts from, so GUI apps get it too and it
# replaces any agent socket set earlier (such as gcr-ssh-agent's). Skipped on
# SSH logins, to keep a forwarded agent (ssh -A).
# The agent only runs while the app does: its "Start automatically on login"
# setting writes ~/.config/autostart/com.bitwarden.desktop.desktop.
if [ -z "${SSH_CONNECTION:-}" ] && [ -d "$HOME/.var/app/com.bitwarden.desktop" ]; then
  export SSH_AUTH_SOCK="$HOME/.var/app/com.bitwarden.desktop/data/.bitwarden-ssh-agent.sock"
fi

# Colored man pages
export MANROFFOPT="-c"
export MANPAGER="less -R --use-color -Dd+r -Du+b"

# Get the aliases and functions. Sourced last, so .bashrc sees the PATH above.
if [ -f ~/.bashrc ]; then
  . ~/.bashrc
fi

#######################################################
# AUTOSTART
#######################################################

# Auto-launch Sway on TTY1 login
if [[ $- == *i* && $(tty 2>/dev/null) == "/dev/tty1" ]]; then
    if command -v sway >/dev/null 2>&1; then
        if read -r -p "Start Sway? [y/N] " REPLY; then
            case "$REPLY" in
                [Yy]|[Yy][Ee][Ss])
                    exec sway
                    ;;
            esac
        fi
    else
        echo "Sway not found. Skipping."
    fi
fi

