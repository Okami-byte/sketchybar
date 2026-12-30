-- Imports
require("helpers")

-- Globals
os_version = macOSversion()

-- Native menu bar extras: AXIdentifiers tried in order, Control Center last
local control_center_id = "com.apple.menuextra.controlcenter"
local function extra(ids, alias)
  table.insert(ids, control_center_id)
  return { ids = ids, alias = alias }
end

menu_items = {
  control_center = { ids = { control_center_id }, alias = "Control Center,BentoBox-0" },
  clock = extra({ "com.apple.menuextra.clock" }),
  sound = extra({ "com.apple.menuextra.sound" }, "Control Center,Sound"),
  video = extra({ "com.apple.menuextra.audiovideo" }),
  wifi = extra({ "com.apple.menuextra.wifi" }, "Control Center,WiFi"),
  battery = extra({ "com.apple.menuextra.battery" }, "Control Center,Battery"),
  display = extra({ "com.apple.menuextra.display" }, "Control Center,Display"),
  user_switcher = extra({ "com.apple.menuextra.user" }, "Control Center,UserSwitcher"),
  bluetooth = extra({ "com.apple.menuextra.bluetooth" }, "Control Center,Bluetooth"),
  -- While media plays, macOS 27 can show a Live Activity pill in place of the Now Playing extra
  media_player = extra({
    "com.apple.menuextra.now-playing",
    "live-activity-pill-com.apple.MediaRemoteUIService",
  }, "Control Center,NowPlaying"),
  focus_mode = extra({ "com.apple.menuextra.focusmode" }, "Control Center,Focus"),
}

-- Fetch config with given defaults
config = fetchConfig(os.getenv("SKETCHYBAR_CONFIG") or "./config.lua", { -- Look & feel
  theme = "rose_pine", -- used when auto_theme is false
  auto_theme = false, -- follow macOS light/dark mode
  theme_dark = "rose_pine",
  theme_light = "rose_pine_dawn",
  transparency = true,
  bar_look = "default",
  font = "SF Pro",
  animate = true,

  -- Behaviour
  controls = {}, -- menu_items entries mirrored as alias items (aliases can't see macOS 27's MenuBarAgent extras)

  -- Technical
  window_manager = "auto", -- "auto" asks scripts/wm.sh which of yabai / rift is active
  notch_width = 180,
  cpu_update_freq = 2,
  perfbc = true, -- Allow command bundling for improved performance
  display_groups = {},
  execs = {}, -- Overrides for executables
})

execs = mergeTables({
  menubar = cmdPath("menubar") or "./helpers/menus/bin/menus",
  ft_haptic = cmdPath("ft-haptic") or "./helpers/ft-haptic",
  media_control = cmdPath("media-control") or log("lua-main", "No media-control in path"),
  bd_cli = cmdPath("betterdisplaycli") or log("lua-main", "No betterdisplaycli in path"),
  identify = cmdPath("identify") or log("lua-main", "No imagemagick in path"),
  magick = cmdPath("magick") or cmdPath("convert") or log("lua-main", "No imagemagick in path"),
  yabai = cmdPath("yabai") or log("lua-main", "No yabai in path"),
  rift = cmdPath("rift-cli") or "/opt/homebrew/bin/rift-cli",
  macmon = cmdPath("macmon") or log("lua-main", "No macmon in path"),
  blueutil = cmdPath("blueutil") or "/opt/homebrew/bin/blueutil",
}, config.execs)

-- "auto": the window manager scripts/wm.sh reports
if config.window_manager == "auto" then
  local wm = shellEval(os.getenv("HOME") .. "/.dotfiles/scripts/wm.sh current 2>/dev/null"):match("%a+")
  config.window_manager = wm or "yabai"
  log("lua-main", "window manager: " .. config.window_manager)
end

local colors = require("helpers/colors")
local palette = colors.getColorPalette(colors.resolveThemeName(config), config.transparency and 180 or 1000) -- Put a huge alpha value to prevent adjusts
local icons = require("helpers/icons")

-- Configure bar properties
local bar = require("bar").setup(palette)
local zones = require("zones").setup(bar, icons, palette)
local items = require("items").setup(bar, zones, icons, palette)

bar.load()
items.load(zones, icons, palette)
zones.load(icons)

-- Follow macOS light / dark mode
if config.auto_theme then
  sbar.add("event", "appearance_change", "AppleInterfaceThemeChangedNotification")
  local watcher = sbar.add("item", "appearance_watcher", { drawing = false, updates = true })
  watcher:subscribe("appearance_change", function()
    -- Short delay so the new AppleInterfaceStyle value is readable on reload
    sbar.delay(0.5, function()
      sbar.exec("sketchybar --reload")
    end)
  end)
end
