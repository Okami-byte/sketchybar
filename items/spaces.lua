local mod = {}
local app_icons = require("helpers.app_icons")

local superscripts = {
  ["0"] = "⁰",
  ["1"] = "¹",
  ["2"] = "²",
  ["3"] = "³",
  ["4"] = "⁴",
  ["5"] = "⁵",
  ["6"] = "⁶",
  ["7"] = "⁷",
  ["8"] = "⁸",
  ["9"] = "⁹",
}

local function toSuperscript(num)
  return tostring(num):gsub(".", function(d)
    return superscripts[d] or d
  end)
end

local function formattedIcon(app, count)
  local icon = app_icons[app] or app_icons["Default"]
  local prefix = count > 1 and (toSuperscript(count) .. " ") or ""
  return prefix .. icon
end

-- Setup
function mod.setup(bar, zones, palette)
  mod.properties = {
    space = {
      padding_left = 2,
      padding_right = 2,

      icon = {
        padding_left = 6,
        padding_right = 7,
        color = palette.colors.yellow,
        highlight_color = palette.colors.red,
      },

      background = {
        height = bar.config.height - 12,
        corner_radius = zones.properties.background.corner_radius - 1,
        color = palette.zone.border,
        drawing = false,
      },

      label = {
        drawing = true,
        padding_right = 13,
        padding_left = 13,
        y_offset = -1,
        width = 0,
        font = "sketchybar-app-font:Regular:16.0",
        background = {
          drawing = true,
          height = bar.config.height - 12,
          color = palette.zone.overlay,
          corner_radius = zones.properties.background.corner_radius - 1,
        },
      },
    },
    separator = {
      padding_left = bar.config.padding - 2,
      padding_right = bar.config.padding - 2,
      associated_display = "active",

      icon = {
        string = "􀯻",
        font = { style = "Semibold", size = 14.0 },
        color = palette.text.muted,
        padding_left = 0,
        padding_right = 4,
        y_offset = 1,
      },

      label = { drawing = false },
    },
    front_app = {
      padding_left = 0,
      padding_right = 0,
      updates = true,
      associated_display = "active",

      background = {
        color = palette.zone.border,
        height = bar.config.height - 13,
        corner_radius = 7,
      },

      icon = {
        string = ":gear:",
        padding_right = 5,
        padding_left = 5,
        font = "sketchybar-app-font:Regular:15.0",
        color = palette.colors.blue,
      },

      label = {
        string = "Gloup",
        padding_left = 0,
        padding_right = 5,
        color = palette.text.primary,
        font = { style = "Black", size = 12.0 },
      },
    },
  }

  mod.palette = palette
  mod.space_count = 15
  mod.items = {}
  return mod
end

-- Show / hide all space items
function mod.show(bool)
  mod.hidden = not bool
  perfbc()
  mod.items["separator"]:set({ drawing = bool })

  if mod.items["front_app"] then
    mod.items["front_app"]:set({ drawing = bool })
  end

  if config.window_manager == "rift" then
    -- like yabai, but empty workspaces past the first three stay hidden
    for i = 1, mod.space_count do
      local item = mod.items[i]
      local on = bool and item.state.drawn ~= false
      sequencedAnimation(item, "tanh", 20, on and { drawing = true } or nil, {
        width = on and "dynamic" or 0,
        label = { width = (on and item.state.appc > 0 and not item.state.selected) and "dynamic" or 0 },
      }, { drawing = on }, true)
    end
  else
    for i = 1, mod.space_count do
      sequencedAnimation(mod.items[i], "tanh", 20, bool and { drawing = true } or nil, {
        width = bool and "dynamic" or 0,
        label = {
          width = (bool and mod.items[i].state.appc > 0 and not mod.items[i].state.selected) and "dynamic" or 0,
        },
      }, {
        drawing = bool,
      }, true)
    end
  end
  perfec()
end

-- ─── Yabai ───────────────────────────────────────────────────────────────────

local function yabaiWindowChange(item, space_index)
  return function(env)
    if not (env.INFO.space == space_index) then
      return
    end

    local c = 0
    local icon_strip = ""

    for k, v in pairs(env.INFO.apps) do
      icon_strip = icon_strip .. formattedIcon(k, v) .. " "
      c = c + 1
    end

    icon_strip = icon_strip:match("^(.-)%s*$")

    mergeTables(item.state, {
      apps = copyTable(env.INFO.apps),
      appc = c,
    }, false)

    if c > 0 then
      sequencedAnimation(item, "tanh", 15, {
        label = { string = icon_strip },
      }, {
        label = { width = (not item.state.selected) and "dynamic" or 0 },
      }, nil, true)

      if not item.state.selected then
        sbar.trigger("space_change")
      end
    else
      sequencedAnimation(item, "tanh", 15, {
        label = { string = "" },
      }, {
        label = { width = 0 },
      }, nil, true)

      sbar.trigger("space_change")
    end
  end
end

local function yabaiSpaceChange(item)
  return function(env)
    item.state.selected = (env.SELECTED ~= "false")

    local show
    local properties = { background = {} }

    if not item.state.selected and item.state.appc >= 1 then
      properties.background.drawing = true
      show = true
    else
      properties.background.drawing = false
      show = false
    end

    sequencedAnimation(item, "tanh", 15, properties, {
      icon = { highlight = env.SELECTED },
      label = { width = show and "dynamic" or 0 },
    }, nil, true)
  end
end

local function yabaiClick(item)
  return function(env)
    local op = (env.BUTTON == "right") and "--destroy" or "--focus"
    sbar.exec("yabai -m space " .. op .. " " .. env.SID)
  end
end

local function yabaiMouseHover(item)
  return function(env)
    if item.state.appc > 0 and item.state.selected == false then
      sbar.exec(execs.ft_haptic)
    end
  end
end

local function loadYabaiSpaces(zones)
  for i = 1, mod.space_count do
    local item = sbar.add(
      "space",
      mergeTables(mod.properties.space, {
        associated_space = i,
        icon = { string = i },
      })
    )

    item.state = { apps = {}, appc = 0, selected = false }

    mod.items[i] = item
    zones.brackets.spaces[i] = item

    item:subscribe("space_change", yabaiSpaceChange(item))
    item:subscribe("space_windows_change", yabaiWindowChange(item, i))
    item:subscribe("mouse.clicked", yabaiClick(item))
    item:subscribe("mouse.entered", yabaiMouseHover(item))
  end

  mod.items["separator"] = sbar.add("item", mod.properties.separator)
  mod.items["separator"]:subscribe({ "mouse.entered", "mouse.exited", "mouse.clicked" }, function(env)
    local item = mod.items["separator"]
    if env.SENDER == "mouse.entered" then
      item:set({ icon = { string = "􀏩" } })
    elseif env.SENDER == "mouse.exited" then
      item:set({ icon = { string = mod.properties.separator.icon.string } })
    else
      sbar.exec("yabai -m space --create")
    end
  end)

  mod.items["front_app"] = sbar.add("item", mod.properties.front_app)
  mod.items["front_app"]:subscribe("mouse.clicked", function(_)
    sbar.exec("yabai -m window --toggle expose")
  end)

  require("helpers.front_app").attach(mod.items["front_app"])
end

-- ─── Rift ───────────────────────────────────────────────────────────────────
-- Workspaces 1-3 always show, the rest only with windows or focus

local rift_keep = 3

local function riftCountApps(windows)
  local apps, c = {}, 0
  for _, w in ipairs(windows or {}) do
    local app = w.app_name or w.bundle_id
    if app then
      if not apps[app] then
        c = c + 1
      end
      apps[app] = (apps[app] or 0) + 1
    end
  end
  return apps, c
end

local function riftIconStrip(apps)
  local names = {}
  for app in pairs(apps) do
    table.insert(names, app)
  end
  table.sort(names)
  local strip = ""
  for _, app in ipairs(names) do
    strip = strip .. formattedIcon(app, apps[app]) .. " "
  end
  return strip:match("^(.-)%s*$")
end

local function riftUpdateItem(item, ws)
  local apps, c = riftCountApps(ws.windows)
  local selected = ws.is_active == true
  local was_drawn = item.state.drawn
  local drawn = ws.index < rift_keep or c > 0 or selected

  item.state.apps = apps
  item.state.appc = c
  item.state.selected = selected
  item.state.drawn = drawn

  if not drawn then
    if was_drawn ~= false then
      item:set({ drawing = false })
    end
    return
  end

  -- Menus are out: keep the state, stay hidden
  if mod.hidden then
    item:set({
      label = { string = riftIconStrip(apps) },
      icon = { highlight = selected },
      background = { drawing = not selected and c > 0 },
    })
    return
  end

  local show = not selected and c > 0
  sequencedAnimation(item, "tanh", 15, {
    drawing = true,
    label = { string = riftIconStrip(apps) },
    background = { drawing = show },
  }, {
    icon = { highlight = selected },
    label = { width = show and "dynamic" or 0 },
  }, nil, was_drawn ~= false)
end

local function riftRefresh()
  sbar.exec(execs.rift .. " query workspaces 2>/dev/null", function(workspaces)
    if type(workspaces) ~= "table" then
      return
    end
    for _, ws in ipairs(workspaces) do
      local item = mod.items[ws.index + 1]
      if item then
        riftUpdateItem(item, ws)
      end
    end
  end)
end

local function loadRiftSpaces(zones)
  for _, event in ipairs({ "rift_workspace_changed", "rift_windows_changed" }) do
    sbar.add("event", event)
  end

  -- Same count as default_workspace_count in rift/config.toml (rift-cli blocks while rift starts)
  local count = 9
  mod.space_count = count

  for i = 1, count do
    local item = sbar.add(
      "item",
      "space." .. i,
      mergeTables(mod.properties.space, {
        associated_display = "active",
        drawing = i <= rift_keep,
        icon = { string = i },
      })
    )

    item.state = { apps = {}, appc = 0, selected = false, drawn = i <= rift_keep }

    mod.items[i] = item
    zones.brackets.spaces[i] = item

    item:subscribe("mouse.clicked", function(env)
      if env.BUTTON == "right" then
        -- close the workspace: its windows move one workspace back
        sbar.exec(os.getenv("HOME") .. "/.dotfiles/rift/scripts/destroy_workspace.sh " .. (i - 1))
      else
        sbar.exec(execs.rift .. " execute workspace switch " .. (i - 1))
      end
    end)
    item:subscribe("mouse.entered", yabaiMouseHover(item))
  end

  -- One watcher refreshes every workspace per event (a single rift query)
  local watcher = sbar.add("item", "rift_spaces_watcher", { drawing = false, updates = true })
  watcher:subscribe(
    { "rift_workspace_changed", "rift_windows_changed", "front_app_switched", "system_woke" },
    riftRefresh
  )
  mod.items["rift_watcher"] = watcher

  mod.items["separator"] = sbar.add("item", mod.properties.separator)
  mod.items["separator"]:subscribe({ "mouse.entered", "mouse.exited", "mouse.clicked" }, function(env)
    local item = mod.items["separator"]
    if env.SENDER == "mouse.entered" then
      item:set({ icon = { string = "􀏩" } })
    elseif env.SENDER == "mouse.exited" then
      item:set({ icon = { string = mod.properties.separator.icon.string } })
    else
      -- new workspace: jumps to the next unused one
      sbar.exec(os.getenv("HOME") .. "/.dotfiles/rift/scripts/new_workspace.sh")
    end
  end)

  mod.items["front_app"] = sbar.add("item", mod.properties.front_app)
  mod.items["front_app"]:subscribe("mouse.clicked", function(_)
    -- rift's Overview (niri-style)
    sbar.exec(execs.rift .. " execute mission-control show-all")
  end)

  require("helpers.front_app").attach(mod.items["front_app"])

  riftRefresh()
end

-- ─── Dispatch ────────────────────────────────────────────────────────────────

function mod.load(zones)
  if config.window_manager == "yabai" then
    loadYabaiSpaces(zones)
  elseif config.window_manager == "rift" then
    loadRiftSpaces(zones)
  end

  return mod
end

return mod
