# True’s SwayFX setup

My Arch Linux desktop setup, built around SwayFX, Waybar, Rofi and Wallust. The configs live in this repository and GNU Stow links them into `~/.config`, so edits made here are the ones your apps use.



https://github.com/user-attachments/assets/d07f4f83-e2e4-425c-b4f8-2c2f4ec3ddd1



## Install

Start with Git, then clone the repo and run the installer:

```sh
sudo pacman -S --needed git
git clone https://github.com/truedawrin/True-sway-dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

The installer checks for conflicts, installs any missing official packages listed in `packages.arch`, installs AUR packages listed in `packages.aur` (including SwayFX), enables Bluetooth, power-profiles-daemon and MPD, installs the low-battery systemd/udev integration, and links `config/` into `~/.config`. SwayFX replaces the upstream `sway` package, but intentionally keeps the `sway` executable, `swaymsg` IPC command and `~/.config/sway` path so these configs and bindings work unchanged. It uses `paru` or `yay` if available; if neither is installed, it builds `paru` from the AUR. Review package prompts as they appear. Existing files that conflict with a Stow link are left alone; the installer prints the paths to move or back up before retrying.

SwayNC is installed as `swaync-git` because its calendar control-center widget is available in the upstream build and not in the stable package version currently in Arch’s repositories.

The installer checks installed package and service state before making changes. Run it again after pulling updates; if everything is already present and linked, it reports that and exits without reinstalling packages. `--check` only reports missing packages, service setup, or link work. `--no-packages` only refreshes the Stow links.

To preview package gaps and link conflicts without changing anything, run `./install.sh --check`. To only refresh the links, use `./install.sh --no-packages`.

## First login

Put your images in `~/Pictures/Wallpapers`, then start a SwayFX session. The wallpaper helper picks up the last wallpaper and Wallust generates matching colors for Waybar, Rofi, Kitty, SwayFX, Swaylock, SwayNC and btop. The wallpaper menu is on **Mod+Shift+W**.

The clipboard history is saved by `cliphist` while SwayFX is running. Copy text or an image, then press **Mod+V** to search the history. The installer reloads SwayFX when it is run inside the session; otherwise, run `swaymsg reload` once after installing to start the clipboard watchers.

The package list includes `greetd` and `greetd-tuigreet` for the TUI login screen. The installer leaves `/etc/greetd/config.toml` and display-manager enablement alone so it does not take over an existing login setup.

The installer starts SwayNC from SwayFX, disables the old Mako user service when present, and enables MPD and Bluetooth. The Wi-Fi click action opens Impala, which needs `iwd` as its Wi-Fi backend; the installer installs both, but does not enable `iwd.service` because that can conflict with NetworkManager or another Wi-Fi backend. Enable it only if you choose iwd to manage Wi-Fi.

The battery module shows the current charge and profile. Middle-click it to choose an available power profile. Battery and charger events refresh the module immediately, with a five-second polling interval as a fallback. The automatic systemd/udev helper switches to `performance` as soon as an external power source is detected; while unplugged, it switches to `power-saver` at 20% or less. If a machine does not expose a `performance` profile, the helper uses `balanced` while charging.

The Waybar arrow opens SwayNC’s overview with a calendar, notification history, clear-all, Do Not Disturb, Wi-Fi and Bluetooth toggles, media controls, volume, brightness, and game mode. The Pomodoro controls start focus/break sessions, pause/resume, reset, change the default intervals, or enter a custom duration; the live countdown appears in Waybar. Edit `~/.config/dotfiles/pomodoro.conf` to choose defaults. Notification history stays available while SwayNC is running. Game mode switches the power profile to performance; SwayFX watches game windows and turns it on automatically for matching Steam game windows, Gamescope and The Witcher 2. Add a case-insensitive app-id or window-title regex to `config/sway/game-window-patterns` for other games. On battery, automatic game mode can temporarily override the 20% saver profile; closing the game restores the normal charger/battery policy.

## Key controls

| Keys | Action |
|---|---|
| Mod+Return | Open Kitty |
| Mod+D | Open the app launcher |
| Mod+V | Search clipboard history |
| Mod+Shift+W | Choose a wallpaper and update colors |
| Mod+Shift+A | Select a region and start or stop a screen recording |
| Mod+Shift+E | Open the power menu |
| F10 | Lock the screen |

Recordings are saved in `~/Videos`. Escape cancels the region selection. The recording helper captures system audio and the active microphone when available. The Waybar camera icon uses the same start/stop action.

## Make it yours

- Edit files under `config/`; they are the live files after installation.
- Change SwayFX bindings in `config/sway/config.d/30-keybinds.conf` (the `sway` path and command names are required for compatibility).
- Arrange the bar in `config/waybar/config.jsonc` and `modules.jsonc`; style it in `style.css`.
- Adjust app packages in `packages.arch` before installing on another Arch machine.
- Add another app by creating `config/<app-name>/` and running `./install.sh`.
- Keep machine-specific files, passwords and generated themes out of Git. Wallust creates its runtime colors when Sway starts or a wallpaper is changed.

After editing SwayFX settings, reload them with `swaymsg reload`. To save changes in Git:

```sh
git add -A
git commit -m "describe the change"
git push
```
