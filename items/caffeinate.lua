-- Keep awake: left click until clicked again, right click for an hour

local mod = {}

local pid_file = "${TMPDIR}/sketchybar/caffeinate_pid"
local timed_seconds = 60 * 60

-- -d display, -i idle sleep, -m disk sleep, -s system sleep (on power)
local caffeinate_cmd = "caffeinate -dims"

-- Setup ----------------------------------------------------------------------
function mod.setup(icons, palette)
  mod.look = {
    off = { icon = { string = icons.caffeinate.off, color = palette.text.muted } },
    on = { icon = { string = icons.caffeinate.on, color = palette.colors.yellow } },
  }

  mod.properties = mergeTables({
    position = "right",
    updates = true, -- the timer can end while the zone is collapsed
    label = { drawing = false },
  }, mod.look.off)
  mod.event = "caffeinate_change"

  return mod
end

-- The caffeinate we started, if it still runs: prints its pid, else nothing
local running_cmd = "pid=$(cat " .. pid_file .. " 2>/dev/null) && ps -p $pid -o comm= | grep -q caffeinate && echo $pid"

-- Calls back with true when our caffeinate is running
local function isRunning(callback)
  sbar.exec(running_cmd, function(pid)
    callback(tostring(pid or ""):match("%d+") ~= nil)
  end)
end

local function refresh()
  isRunning(function(on)
    mod.item:set(on and mod.look.on or mod.look.off)
  end)
end

-- Triggered when caffeinate starts and when it ends
local function start(seconds)
  local cmd = caffeinate_cmd .. (seconds and (" -t " .. seconds) or "")
  local trigger = "sketchybar --trigger " .. mod.event
  sbar.exec(table.concat({
    "mkdir -p ${TMPDIR}/sketchybar; (",
    cmd .. " & echo $! > " .. pid_file .. "; " .. trigger .. ";",
    "wait; rm -f " .. pid_file .. "; " .. trigger,
    ") > /dev/null 2>&1 &",
  }, " "))
end

local function stop()
  sbar.exec(running_cmd .. " | xargs kill") -- its shell then triggers the event
end

-- Load -----------------------------------------------------------------------
function mod.load(icons, palette)
  sbar.add("event", mod.event)
  mod.item = sbar.add("item", mod.properties)

  mod.item:subscribe({ mod.event, "forced", "system_woke" }, refresh)
  mod.item:subscribe("mouse.clicked", function(env)
    isRunning(function(on)
      if on then
        stop()
      else
        start(env.INFO.button == "right" and timed_seconds or nil)
      end
    end)
  end)

  return mod
end

return mod
