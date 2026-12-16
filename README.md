# GNU Stow dotfiles

This repository contains personal desktop and shell configuration organized as GNU Stow packages. Each top-level application directory is a package whose contents mirror paths beneath `$HOME`; Stow creates symlinks from those package paths into the home directory.

## Packages

Current packages are `alacritty`, `bash`, `bin`, `fuzzel`, `kanshi`, `mako`, `starship`, `sway`, `swayidle`, `swaylock`, `systemd`, `tmux`, and `waybar`.

For example, `bash/.bashrc` deploys as `~/.bashrc`, and `sway/.config/sway/config` deploys as `~/.config/sway/config`. The `bin` package deploys audited helper scripts from `bin/.local/bin/` into `~/.local/bin/`.

## Install packages

Install GNU Stow and the dependencies you need, clone this repository, then run Stow from its root. Choose only the packages you want:

```sh
cd ~/dotfiles
stow --target="$HOME" bash
stow --target="$HOME" sway
```

Install any other individual package by replacing the package name. To deploy the helper scripts, run:

```sh
stow --target="$HOME" bin
```

Stow does not overwrite existing conflicting files. Back up or move conflicting target files before deploying. To preview changes without deploying, use `stow --no --verbose --target="$HOME" PACKAGE`.

## Helper scripts and dependencies

The `bin` package contains only `calc-menu`, `power-menu`, `toggle-theme`, `set-wallpaper`, `brightness-menu`, `monitor-menu`, and `take-screenshot`. Sway key bindings refer to these names beneath `~/.local/bin`.

The scripts expect these external programs or services, as applicable:

- `calc-menu`: `qalc`, `fuzzel`, `notify-send`, `wl-copy`, `sed`, `grep`, and `tail`.
- `power-menu`: `fuzzel`, `notify-send`, `swaymsg`, `loginctl`, and `systemctl`.
- `toggle-theme`: `gsettings`, `systemctl`, `makoctl`, `swaymsg`, and the configuration files deployed by the related packages. It calls `set-wallpaper` when changing theme.
- `set-wallpaper`: `find`, `shuf`, `readlink`, `systemctl`, and `swaybg` service.
- `brightness-menu`: `ddcutil`, `fuzzel`, `notify-send`, `awk`, and `seq`; DDC/CI support and access to the display are required. `DDC_DISPLAY` optionally selects a display number and defaults to `1`.
- `monitor-menu`: the Kanshi service and `kanshictl`, `fuzzel`, `notify-send`, `sed`, and `wc`.
- `take-screenshot`: `grim`, `wl-copy`, `notify-send`, `swaymsg`, and `jq`; `slurp` is additionally needed for region capture.

Standard shell utilities such as `sh`, `bash`, `mkdir`, `ln`, `cat`, and `date` are also used. The Sway, Kanshi, Mako, Waybar, Alacritty, and other application configurations have their own application/package dependencies.

### Local directories

`set-wallpaper` expects images in `$HOME/Pictures/wallpapers/light/` and `$HOME/Pictures/wallpapers/dark/`; those images are not included. It stores the chosen wallpaper link under `${XDG_STATE_HOME:-$HOME/.local/state}/theme/` and restarts `swaybg.service`.

`take-screenshot` saves images to `$SCREENSHOT_DIR` when set, or `$HOME/Pictures/Screenshots/` otherwise. It also copies each captured image to the Wayland clipboard. Screenshot folders and image contents are local user data, not repository content.

## Machine-specific configuration

Kanshi profiles match the built-in connector `eDP-1` and two specific external monitor identifiers. Those identifiers are intentionally preserved so monitor selection behavior remains unchanged. If your hardware differs, review and adapt the `output` match expressions and modes in `kanshi/.config/kanshi/config` before stowing that package. The generic profile names `external-docked`, `external-4k-docked`, and `external-4k` replace the previous local labels; use the new names with `kanshictl switch`.

Sway configuration also starts applications and uses system paths/services. Review it for your environment before deployment. `toggle-theme` assumes the related theme files have been deployed and that the named GTK themes are installed.

## Avoiding conflicts

Inspect existing files in your home directory before stowing. GNU Stow will report conflicts rather than replace them. Back up files you want to keep, resolve or remove conflicting targets deliberately, then retry. Deploy packages individually so you can identify which package causes a conflict. Use Stow's no-action mode first when unsure:

```sh
stow --no --verbose --target="$HOME" sway
```

Do not stow both this repository and another package that manages the same target paths unless you have checked how their links interact.

## Systemd user units

The `systemd` Stow package contains the five manually maintained user services for Kanshi, the MATE PolicyKit agent, Swaybg, Swayidle, and Wlsunset. They are placed under `systemd/.config/systemd/user/` and deploy beneath `~/.config/systemd/user/`.

These units depend on `graphical-session.target` and the corresponding installed applications: Kanshi (`kanshi` and `kanshictl`), MATE PolicyKit (`/usr/lib/mate-polkit/polkit-mate-authentication-agent-1`), Swaybg, Swayidle, and Wlsunset. The Kanshi unit reads the Kanshi configuration; Swayidle reads the Swayidle configuration. Swaybg reads the wallpaper symlink under `${XDG_STATE_HOME:-$HOME/.local/state}/theme/wallpaper`, which is managed by `set-wallpaper`. Wlsunset contains fixed Madrid coordinates; change them deliberately if deploying elsewhere.

After stowing the package, reload the user manager so it sees the unit definitions:

```sh
systemctl --user daemon-reload
```

Enable only the services wanted for the destination machine and session. For example:

```sh
systemctl --user enable kanshi.service
```

The units use `WantedBy=graphical-session.target`; enablement creates links in that target's `.wants/` directory. The source machine's `sway-session.target.wants/` symlinks are intentionally not part of this package. They include local enablement links and application-managed Mako and Waybar units; recreate any desired enablement deliberately with `systemctl --user enable`. Do not stow or copy those links as configuration.
