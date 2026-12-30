# The Utility Bar

A quiet little bar for macOS. Built on [SketchyBar](https://github.com/FelixKratz/SketchyBar) and written in Lua with [SbarLua](https://github.com/FelixKratz/SbarLua), dressed in Rosé Pine, and shaped around the notch. Everything you need is there when it matters.

> [!IMPORTANT]
> All credit goes out to - [Kcraft059/sketchybar-config](https://github.com/Kcraft059/sketchybar-config) as their bar is the blueprint of this thing. I first started on their shell version, saw that they were at the beginning stages of a lua port and ran with that. Please, go take a look and star their repo alongside FelixKratz.

![The bar on the desktop](screenshots/desktop.jpg)

## A closer look

https://github.com/user-attachments/assets/afc1d7d5-0375-48a4-ae66-3dc6a513a1ef

![The bar with the extras out](screenshots/bar-extras.png)
![The bar showing app menus and the CPU graph](screenshots/bar-menus-cpu.png)

## What's on it

**On the left**
- **Spaces**, each with the icons of the apps living there. Works with [yabai](https://github.com/koekeishiya/yabai) or [rift](https://github.com/acsandmann/rift).

> [!NOTE]
> No, it does not work with aerospace and no I will never add it. I just didn't like it, so I have no desire to bridge that gap.

- **The front app.** Right-click the logo and the spaces step aside for the app's own menus, clickable right from the bar. Right-click again to bring the spaces back.

**Around the notch**
- **Now playing**: cover art, title and artist. Hover to let long titles scroll, click the art to play or pause, click the title to open the Now Playing controls.

**On the right**
- **Display, Wi-Fi and battery.**
- **Sound**: click for a volume slider, right-click for the native menu.
- **Mic and camera**: click the mic to mute it, right-click to pick an input. The camera lights up while something is using it.
- **Control Center**, and the **date and time**. Click the clock to see the seconds for a moment, right-click for the native clock menu.

**The extras**

The small arrow on the right keeps two things out of sight.
- **Left-click** for Bluetooth, the current user, and how many Homebrew packages are waiting on an update. Bluetooth opens the native macOS menu.
- **Right-click** for a CPU graph with the busiest process and how many watts the Mac is drawing.

**Tucked in `items/`, off by default**

Two more items are there if you want them: the current Focus mode, and a keep-awake toggle. Add any of them to `items/init.lua` next to the others. I honestly thought they were cool, but the bluetooth bit suits my style the best. Yes, those are both *vibe coded* as I don't care too much about that for fun little projects.

## Installation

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

Some items get a little help from other tools when they're around: `blueutil` (Bluetooth), `macmon` (CPU watts), `media-control` (now playing), `betterdisplaycli` (display) and `imagemagick` (cover art). So, if something isn't working then try installing those to see if something was missing.

## Customizations

The defaults live in `init.lua`. To change them on your own machine, make a `config.lua` next to it (git ignores it) and set only what you want different:

```lua
theme = "tokyo_night"    -- rose_pine, rose_pine_dawn, catppuccin_mocha, catppuccin_latte,
                         -- catppuccin_frappe, kopicat, kanagawa, tokyo_night, solarized_osaka
auto_theme = true        -- follow macOS light and dark mode, using theme_dark / theme_light
bar_look = "compact"     -- a flat, full-width bar
window_manager = "rift"  -- "yabai" or "rift"; "auto" asks my dotfiles' scripts/wm.sh and falls back to yabai
```

## Older versions

Earlier bars I used before this one, each kept on its own branch with its history. They're not maintained.

- [`archive/bash`](https://github.com/Okami-byte/sketchybar/tree/archive/bash): the shell version this Lua bar was ported from, built on Kcraft059's shell config
- [`archive/full`](https://github.com/Okami-byte/sketchybar/tree/archive/full): a Lua bar built on [FelixKratz's dotfiles](https://github.com/FelixKratz/dotfiles)
- [`archive/minimal`](https://github.com/Okami-byte/sketchybar/tree/archive/minimal): a stripped-down take on the one above

To grab one: `git clone -b archive/bash https://github.com/Okami-byte/sketchybar.git ~/.config/sketchybar`

## Thanks

- [FelixKratz](https://github.com/FelixKratz) for SketchyBar and SbarLua
- [Kcraft059/sketchybar-config](https://github.com/Kcraft059/sketchybar-config) for the starting point
- [kvndrsslr/sketchybar-app-font](https://github.com/kvndrsslr/sketchybar-app-font) for the app icons
