local mod = {}

function mod.setup(items, icons, palette)
  mod.properties = {
    updates = true,

    position = "right",
    padding_left = 2,
    padding_right = 5,

    icon = {
      string = icons.camera.inactive,
      width = 22,
      font = { size = 14.0 },
      padding_right = items.config.padding.outer - 2,
      color = palette.colors.purple,
    },

    label = { drawing = false },
  }
  mod.icon = {
    active = { string = icons.camera.active, color = palette.colors.red },
    inactive = { string = icons.camera.inactive, color = palette.colors.purple },
  }
  mod.event = "camera_update"
  -- Mic in-use state comes from the same Control Center stream; items/mic.lua listens for it
  mod.mic_event = "mic_in_use"

  return mod
end

local function loadStream(event_name)
  sbar.exec([[
    #SKETCHYBAR_CAMERA_STREAM#

    lastpid=$(cat ${TMPDIR}/sketchybar/camera_pids 2> /dev/null || echo 0);

    if ps -p $lastpid -o command= | grep '#SKETCHYBAR_CAMERA_STREAM#' > /dev/null; then 
      kill -9 $(pgrep -P $lastpid) $lastpid
    fi;

    mkdir -p ${TMPDIR}/sketchybar;

    (
			/usr/bin/log stream --style compact --predicate 'process == "ControlCenter" && eventMessage BEGINSWITH "Active activity attributions changed to"' | \
			while IFS= read -r line; do
				case "$line" in
					*"Active activity attributions changed to"*) ;;
					*) continue ;;
				esac
				case "$line" in *'"cam:'*) cam=true ;; *) cam=false ;; esac
				case "$line" in *'"mic:'*) mic=true ;; *) mic=false ;; esac
				sketchybar --trigger ]] .. event_name .. [[ "INFO=$cam" --trigger ]] .. mod.mic_event .. [[ "INFO=$mic"
			done
    ) > /dev/null 2>&1 &
    echo $! > ${TMPDIR}/sketchybar/camera_pids;
	]], function(result, exit_code)
    log("camera-stream", "Exited with code: " .. exit_code)
  end)
end

local function updateState(state)
  mod.item:set({ icon = state and mod.icon.active or mod.icon.inactive })
end

function mod.load()
  sbar.add("event", mod.event)
  sbar.add("event", mod.mic_event)
  loadStream(mod.event)

  mod.item = sbar.add("item", mod.properties)
  mod.item:subscribe(mod.event, function(env)
    updateState(env.INFO == "true")
  end)

  mod.item:subscribe("mouse.clicked", function(env)
    sbar.exec('open "x-apple.systempreferences:com.apple.preference.security?Privacy_Camera"')
  end)

  return mod
end

return mod
