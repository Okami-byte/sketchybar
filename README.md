# sketchybar

My [SketchyBar](https://github.com/FelixKratz/SketchyBar) config for macOS, written in Lua with [SbarLua](https://github.com/FelixKratz/SbarLua). It's sized around the notch, ships with nine color themes, and works with [yabai](https://github.com/koekeishiya/yabai) or [rift](https://github.com/acsandmann/rift).

It's part of my [dotfiles](https://github.com/Okami-byte/dotfiles), which pull it in as a git submodule.

![Left side of the bar](screenshots/left-bar.gif)
![Right side of the bar](screenshots/right-bar.gif)

## What's on the bar

- **Spaces**: one item per space with its app icons, for yabai or rift
- **Front app menus**: the current app's menus, clickable from the bar
- **Media player**: what's playing, with controls
- **CPU**: load graph, the busiest process and package power
- **Wi-Fi, Bluetooth, sound, mic, camera, display, battery**: popups for each, and the native macOS menu a click away
- **Homebrew updates** (outdated package count), **user** and **date/time**

### Extra items (in `items/`, not loaded by default)

- **Coding agents**: the most urgent status across your agents (blocked, working, done), read from tmux, herdr or Rex
- **Home servers**: one icon for all of them, checked every minute, with NetBird status
- **Reminders**: overdue and due-today counts, with a popup list
- **Focus**: the current Focus mode in its own icon and color
- **Keep awake**: a caffeinate toggle (right click for one hour)

To turn one on, add it to `items/init.lua` next to the others.

## Install

```sh
brew install felixkratz/formulae/sketchybar

# SbarLua, the Lua module the config runs on
git clone https://github.com/FelixKratz/SbarLua.git /tmp/SbarLua
(cd /tmp/SbarLua && make install)

# App icons used by the spaces item
curl -fsSL -o ~/Library/Fonts/sketchybar-app-font.ttf \
  https://github.com/kvndrsslr/sketchybar-app-font/releases/latest/download/sketchybar-app-font.ttf

git clone https://github.com/Okami-byte/sketchybar.git ~/.config/sketchybar
brew services start sketchybar
```

Some items use extra tools when they're installed: `blueutil` (Bluetooth), `macmon` (CPU power), `media-control` (player), `betterdisplaycli` (display) and `imagemagick` (album art).

## Configure

The defaults are in `init.lua`. To change them on your machine, create `config.lua` next to it (git ignores it) and set only what you want to change:

```lua
theme = "tokyo_night"    -- rose_pine, rose_pine_dawn, catppuccin_mocha, catppuccin_latte,
                         -- catppuccin_frappe, kopicat, kanagawa, tokyo_night, solarized_osaka
auto_theme = true        -- follow macOS light/dark mode, using theme_dark / theme_light
bar_look = "compact"     -- flat, full-width bar
window_manager = "rift"  -- "yabai" or "rift"; "auto" asks my dotfiles' scripts/wm.sh and falls back to yabai
```

## Credits

- [FelixKratz](https://github.com/FelixKratz) for SketchyBar and SbarLua
- [Kcraft059/sketchybar-config](https://github.com/Kcraft059/sketchybar-config), the config this one started from
- [kvndrsslr/sketchybar-app-font](https://github.com/kvndrsslr/sketchybar-app-font) for the app icons
