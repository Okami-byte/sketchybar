-- Focus mode, read from macOS's DoNotDisturb files (needs Full Disk Access)

local mod = {}

local db_path = os.getenv("HOME") .. "/Library/DoNotDisturb/DB/"
local update_freq = 5 -- seconds

local function readFile(path)
  local f = io.open(path, "r")
  if not f then
    return nil
  end
  local s = f:read("a")
  f:close()
  return s
end

-- Active mode id; the file also keeps ended ones
local warned = false
local function activeMode()
  local s = readFile(db_path .. "Assertions.json")
  if not s and not warned then
    warned = true
    log("focus", "Can't read " .. db_path .. "Assertions.json: give sketchybar Full Disk Access")
  end
  local active = s and s:match('"storeAssertionRecords"%s*:%s*(%b[])')
  return active and active:match('"assertionDetailsModeIdentifier"%s*:%s*"([^"]+)"')
end

-- { [mode id] = { symbol = "moon.fill", tint = "systemIndigoColor" } }
local function modeStyles()
  local styles = {}
  local s = readFile(db_path .. "ModeConfigurations.json") or ""
  for m in s:gmatch('"mode"%s*:%s*(%b{})') do
    local id = m:match('"modeIdentifier"%s*:%s*"([^"]+)"')
    if id then
      styles[id] = {
        symbol = m:match('"symbolImageName"%s*:%s*"([^"]+)"'),
        tint = m:match('"tintColorName"%s*:%s*"([^"]+)"'),
      }
    end
  end
  return styles
end

-- Setup ----------------------------------------------------------------------
function mod.setup(icons, palette)
  local c = palette.colors

  -- macOS tint names -> palette, so modes keep their color in every theme
  mod.tints = {
    systemIndigoColor = c.blue,
    systemBlueColor = c.blue,
    systemTealColor = c.cyan,
    systemCyanColor = c.cyan,
    systemMintColor = c.cyan,
    systemGreenColor = c.cyan,
    systemPurpleColor = c.purple,
    systemPinkColor = c.purple,
    systemRedColor = c.red,
    systemOrangeColor = c.orange,
    systemBrownColor = c.orange,
    systemYellowColor = c.yellow,
    systemGrayColor = palette.text.subtle,
  }

  mod.properties = {
    position = "right",
    update_freq = update_freq,
    icon = {
      string = icons.focus.off,
      color = palette.text.muted,
    },
    label = { drawing = false },
  }

  return mod
end

local function update(icons, palette)
  local styles -- read once, again only when an unknown mode turns on

  return function()
    local id = activeMode()
    if not id then
      mod.item:set({ icon = { string = icons.focus.off, color = palette.text.muted } })
      return
    end

    if not (styles and styles[id]) then
      styles = modeStyles()
    end
    local style = styles[id] or {}

    mod.item:set({
      icon = {
        string = icons.focus[style.symbol] or icons.focus.default,
        color = mod.tints[style.tint] or palette.colors.blue,
      },
    })
  end
end

-- Load -----------------------------------------------------------------------
function mod.load(icons, palette)
  mod.item = sbar.add("item", mod.properties)

  local refresh = update(icons, palette)
  mod.item:subscribe({ "routine", "forced", "system_woke" }, refresh)
  mod.item:subscribe("mouse.clicked", function()
    -- The Focus menu bar item if it's shown, else Control Center
    clickMenuExtra({ "com.apple.menuextra.focusmode", "com.apple.menuextra.controlcenter" })
    -- Catch the change made from the menu without waiting for the routine
    sbar.delay(2, refresh)
    sbar.delay(5, refresh)
  end)

  return mod
end

return mod
