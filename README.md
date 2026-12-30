# sketchybar

A quiet little bar for macOS. Built on [SketchyBar](https://github.com/FelixKratz/SketchyBar) and written in Lua with [SbarLua](https://github.com/FelixKratz/SbarLua), dressed in Rosé Pine, and shaped around the notch. It shows what matters and keeps the rest tucked away until you ask for it.

![The bar on the desktop](screenshots/desktop.jpg)

It lives inside my [dotfiles](https://github.com/Okami-byte/dotfiles) as a submodule, but it's happy on its own too.

## A closer look

<!-- demo video -->

![The bar with the extras out](screenshots/bar-extras.png)
![The bar showing app menus and the CPU graph](screenshots/bar-menus-cpu.png)

## What's on it

**On the left**
- **Spaces**, each with the icons of the apps living there. Works with [yabai](https://github.com/koekeishiya/yabai) or [rift](https://github.com/acsandmann/rift).
- **The front app.** Right-click the logo and the spaces step aside for the app's own menus, clickable right from the bar. Right-click again to bring the spaces back.

**Around the notch**
- **Now playing**: cover art, title and artist. Hover to let long titles scroll, click the art to play or pause, click the title to open the Now Playing controls.

**On the right**
- **Display, Wi-Fi and battery.**
- **Sound**: click for a volume slider, right-click for the native menu.
- **Mic and camera**: click the mic to mute it, right-click to pick an input. The camera lights up while something is using it.
- **Control Center**, and the **date and time**. Click the clock to see the seconds for a moment, right-click for the native clock menu.

**Behind the arrow**

The small arrow on the right keeps two things out of sight. Only one comes out at a time, and any click puts it back.
- **Left-click** for Bluetooth, the current user, and how many Homebrew packages are waiting on an update. Bluetooth opens the native macOS menu.
- **Right-click** for a CPU graph with the busiest process and how many watts the Mac is drawing.

**Tucked in `items/`, off by default**

A few more items are there if you want them: coding agent status (tmux, herdr or Rex), home server health with NetBird, Reminders due today, the current Focus mode, and a keep-awake toggle. Add any of them to `items/init.lua` next to the others.

## Getting it running

```sh
brew install felixkratz/formulae/sketchybar

# SbarLua, the Lua module the config runs on
git clone https://github.com/FelixKratz/SbarLua.git /tmp/SbarLua
(cd /tmp/SbarLua && make install)

# App icons for the spaces
curl -fsSL -o ~/Library/Fonts/sketchybar-app-font.ttf \
  https://github.com/kvndrsslr/sketchybar-app-font/releases/latest/download/sketchybar-app-font.ttf

git clone https://github.com/Okami-byte/sketchybar.git ~/.config/sketchybar
brew services start sketchybar
```

Some items get a little help from other tools when they're around: `blueutil` (Bluetooth), `macmon` (CPU watts), `media-control` (now playing), `betterdisplaycli` (display) and `imagemagick` (cover art).

## Making it yours

The defaults live in `init.lua`. To change them on your own machine, make a `config.lua` next to it (git ignores it) and set only what you want different:

```lua
theme = "tokyo_night"    -- rose_pine, rose_pine_dawn, catppuccin_mocha, catppuccin_latte,
                         -- catppuccin_frappe, kopicat, kanagawa, tokyo_night, solarized_osaka
auto_theme = true        -- follow macOS light and dark mode, using theme_dark / theme_light
bar_look = "compact"     -- a flat, full-width bar
window_manager = "rift"  -- "yabai" or "rift"; "auto" asks my dotfiles' scripts/wm.sh and falls back to yabai
```

## Thanks

- [FelixKratz](https://github.com/FelixKratz) for SketchyBar and SbarLua
- [Kcraft059/sketchybar-config](https://github.com/Kcraft059/sketchybar-config), where this bar first started
- [kvndrsslr/sketchybar-app-font](https://github.com/kvndrsslr/sketchybar-app-font) for the app icons
