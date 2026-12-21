# ThinkPad Extras for Omarchy

[По-русски](README.ru.md) · [Dark](https://github.com/kapatych-be/omarchy-thinkpad-theme) · [Light](https://github.com/kapatych-be/omarchy-thinkpad-light-theme) · [Release notes](CHANGELOG.md)

A red TrackPoint menu button, a live hardware dashboard and an optional lock screen that places the clock on the quiet side of each illustration. The two themes work independently of these extras.

![ThinkPad Lock on the Pixel Room wallpaper](docs/lock.png)

| ThinkPad Settings | Live readings on a ThinkPad T14 Gen 1 |
| --- | --- |
| ![Settings](docs/settings.png) | ![Dashboard](docs/dashboard.png) |

Tested on Omarchy 4.6.1, Hyprland and Quickshell. Current menu labels and dashboard text are in Russian. Battery health is full capacity divided by design capacity. Missing sensors display a dash.

## Lock screen gallery

Quickshell previews. Click any image to open it at full resolution.

| Dark | Light |
| --- | --- |
| [![Dark · Trackpoint](docs/trackpoint-dark.jpg)](docs/trackpoint-dark.jpg) | [![Light · Trackpoint](docs/trackpoint-light.jpg)](docs/trackpoint-light.jpg) |
| [![Dark · Bonsai](docs/bonsai-dark.jpg)](docs/bonsai-dark.jpg) | [![Light · Bonsai](docs/bonsai-light.jpg)](docs/bonsai-light.jpg) |
| [![Dark · Coffee](docs/coffee-dark.jpg)](docs/coffee-dark.jpg) | [![Light · Coffee](docs/coffee-light.jpg)](docs/coffee-light.jpg) |

## Try the dashboard first

Requires Quickshell, Python 3.11+ and Linux sysfs. BlexMono Nerd Font Mono is recommended. Power profile detection uses powerprofilesctl or the platform profile when available.

```bash
git clone https://github.com/kapatych-be/omarchy-thinkpad-extras.git
cd omarchy-thinkpad-extras
qs -p "$PWD/studio"
```

Press Esc or Q to close. The dashboard reads local metrics every three seconds.

## Install the settings menu

Install [Dark](https://github.com/kapatych-be/omarchy-thinkpad-theme) and [Light](https://github.com/kapatych-be/omarchy-thinkpad-light-theme) first for both color choices. Read [setup.py](setup.py) and run as your desktop user. Choose the flags **before** installing.

```bash
python3 setup.py check
python3 setup.py install
omarchy menu refresh
omarchy menu summon thinkpad
```

- Default installs the dashboard, menu commands, saver and visual lock style selector. It appends entries to the user menu and adds a theme hook. The previous menu is saved under `~/.local/state/thinkpad-extras/`.
- Add `--widgets` to both Python commands to copy the bar and OSD plugins. Enable only the ones you want. The installer leaves your current bar layout intact.
- Add `--cursors` to build both pointers. Requires ImageMagick, librsvg, Adwaita and gsettings. The cursor hook respects other custom pointer themes.
- A conflicting file stops installation. To change flags, remove the previous installation first. The installer does not overwrite your terminal settings or install a session lock service.

### Bar and indicators

![Bar example](docs/bar.png)

```bash
omarchy-shell shell rescanPlugins
omarchy plugin enable thinkpad.trackpoint --section left
omarchy plugin enable thinkpad.mic --section right
omarchy plugin enable thinkpad.osd
```

The red button opens Omarchy on left click, Settings on middle click and a terminal on right click. Other widget IDs are `thinkpad.workspaces`, `thinkpad.power` and `thinkpad.separator`. Replace the corresponding stock widgets to avoid duplicates. The power panel and OSD are local variants of Omarchy components. Review them after Omarchy upgrades.

![Segmented volume OSD](docs/osd.png)

### Shortcuts and window size

Add any of these to `~/.config/hypr/bindings.lua` after checking for conflicts.

```lua
o.bind("SUPER + CTRL + F12", "ThinkPad Dashboard", "~/.local/bin/thinkpad-dashboard")
o.bind("SUPER + SHIFT + F12", "ThinkPad Settings", "omarchy-menu summon thinkpad")
```

For a floating dashboard add this to `~/.config/hypr/looknfeel.lua`.

```lua
o.window({ class = "^org[.]quickshell$", title = "^ThinkPad Dashboard$" }, { float = true, center = true, size = { 490, 550 } })
```

### Lock appearance

The three field styles work with the stock Omarchy lock. The clock, layout, battery and automatic placement require the [optional visual patch](lock/README.md). Preview before locking. The preview does not protect your session.

![Minimal password field](docs/minimal.png)

### Terminal and screensavers

```bash
fastfetch -c "$PWD/terminal/thinkpad.jsonc"
STARSHIP_CONFIG="$PWD/terminal/starship.toml" starship prompt
omarchy-launch-screensaver force --input "$PWD/screensaver.txt"
```

![Think pulse](docs/pulse.png)

After installation, run `qs -p ~/.config/thinkpad-studio/saver.qml` for the animated dot. Move the pointer or press a key to exit. It is a visual overlay. The [boot mockup](docs/splash.png) runs with `~/.local/bin/thinkpad-dashboard splash` and makes no boot changes.

## Remove

Disable the extras you enabled with `omarchy plugin disable <id>`. If you installed the optional lock, restore the built-in lock first as described in its guide. Remove manual keybindings and window rules. Then run from this checkout:

```bash
python3 setup.py remove
omarchy menu refresh
```

The uninstaller checks file hashes and refuses to discard edits. Settings you applied through Omarchy, such as the active theme, remain selected.

## Development and credits

Run `bash test.sh` for an isolated install, conflict and removal test. The tests do not activate any plugins. [Contribution guide](CONTRIBUTING.md).

Based on [Omarchy](https://github.com/omacom/omarchy) under the [MIT license](LICENSE). Independent project, unaffiliated with Lenovo or IBM. Wallpaper illustrations in screenshots were generated with AI.
