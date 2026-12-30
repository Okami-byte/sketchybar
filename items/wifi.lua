local popup = require("helpers/popup")

local mod = {}

-- Setup
function mod.setup(icons, palette)
  mod.config = {
    popup_width = 250,
  }

  mod.properties = {
    position = "right",

    icon = {
      string = "􀙇",
    },

    label = {
      string = "FTN-0b28",
      max_chars = 10,
      scroll_duration = 80,
    },
  }

  return mod
end

local function update(items, item, icons, palette)
  return function(env)
    sbar.exec(
      [=[
      # Highest-priority active interface (scutil lists them in service order; utun/VPN is skipped)
      interface=$(scutil --nwi | grep -oE -m1 'en[0-9]+')
      wifi_dev=$(networksetup -listallhardwareports | awk '/^Hardware Port: Wi-Fi/ {getline; print $2}')

      if [[ $interface ]]; then
        wifi_active=true
        wifi_ip=$(ipconfig getifaddr $interface)
        if [[ $interface == "$wifi_dev" ]]; then
          kind=wifi
          wifi_ssid=$(networksetup -listpreferredwirelessnetworks $interface | sed -n '2p' | xargs) # Working as of macOS 26.3
          sname=$(ipconfig getsummary $interface | grep sname | awk '{print $3}')
        else
          kind=ethernet
        fi
      else
        wifi_active=false
      fi

      #      Connected,Interface,Adress,SSID,Hotspot,Kind
      printf "%s\n%s\n%s\n%s\n%s\n%s" "$wifi_active" "${interface:--}" "${wifi_ip:--}" "${wifi_ssid:--}" "${sname:--}" "${kind:--}"
    ]=],
      function(result, exit_code)
        local wifi_infos = strSplit(result, "\n")

        local properties = { icon = {}, label = {} }
        wifi_infos[1] = wifi_infos[1] ~= "false"

        -- The ethernet glyph only exists in the Nerd Font; every other state uses the default icon font.
        properties.icon.font = items.defaults.icon.font

        if wifi_infos[1] and wifi_infos[6] == "ethernet" then -- Wired: icon only
          properties.icon.font = { family = icons.nerd_font, style = "Regular", size = 16.0 }
          properties.icon.string = icons.wifi.ethernet
          properties.icon.color = palette.colors.blue
          properties.icon.padding_right = 0
          properties.label.drawing = false

          if wifi_infos[3] == "-" then -- Local IP
            properties.icon.color = palette.colors.yellow
          end
        elseif wifi_infos[1] then -- Wifi avail
          if wifi_infos[5] == "-" then -- Sname
            properties.icon.string = icons.wifi.connected
            properties.icon.color = palette.colors.blue
          else
            properties.icon.string = icons.wifi.hotspot
            properties.icon.color = palette.colors.cyan
          end

          if wifi_infos[4] == "-" then -- SSID
            properties.icon.padding_right = 0
            properties.label.drawing = false
          else
            properties.icon.padding_right = items.config.padding.inner
            properties.label = { string = wifi_infos[4], drawing = true }
          end

          if wifi_infos[3] == "-" then -- Local IP
            properties.icon.string = icons.wifi.error
            properties.icon.color = palette.colors.yellow
          end
        else
          properties.icon.color = palette.colors.red
          properties.icon.string = icons.wifi.disconnected
          properties.icon.padding_right = 0
          properties.label.drawing = false
        end

        item:set(properties)
      end
    )
  end
end

local function addPopupItems(item, icons)
  mod.ssid = sbar.add("item", {
    position = "popup." .. item.name,
    icon = {
      font = { style = "Bold" },
      string = icons.wifi.router or icons.wifi.connected,
    },
    width = mod.config.popup_width,
    align = "center",
    label = {
      font = { size = 15, style = "Bold" },
      max_chars = 18,
      string = "…",
    },
    background = { color = 0x00000000 },
  })

  mod.hostname = popup.row(item, "Hostname:", mod.config.popup_width)
  mod.hostname:set({ label = { max_chars = 24 } })
  mod.ip = popup.row(item, "IP:", mod.config.popup_width)
  mod.mask = popup.row(item, "Subnet:", mod.config.popup_width)
  mod.router = popup.row(item, "Router:", mod.config.popup_width)
end

local function fetchDetails()
  sbar.exec("networksetup -getcomputername", function(result)
    mod.hostname:set({ label = result })
  end)
  sbar.exec("scutil --nwi | grep -oE -m1 'en[0-9]+'", function(iface)
    local interface = iface:gsub("%s+", "")
    sbar.exec("ipconfig getifaddr " .. interface, function(result)
      mod.ip:set({ label = result })
    end)
    -- Title row: the SSID on Wi-Fi, the hardware port name (e.g. "Realtek LAN") when wired
    sbar.exec(
      "port=$(networksetup -listallhardwareports | grep -B1 'Device: "
        .. interface
        .. "$' | sed -n 's/^Hardware Port: //p'); "
        .. 'if [ "$port" = Wi-Fi ]; then networksetup -listpreferredwirelessnetworks '
        .. interface
        .. " | sed -n '2p' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//'; else echo \"$port\"; fi",
      function(result)
        mod.ssid:set({ label = result })
      end
    )
    sbar.exec("ipconfig getoption " .. interface .. " subnet_mask", function(result)
      mod.mask:set({ label = result })
    end)
    sbar.exec("ipconfig getoption " .. interface .. " router", function(result)
      mod.router:set({ label = result })
    end)
  end)
end

local function copyLabel(env)
  local label = sbar.query(env.NAME).label.value
  sbar.exec('echo "' .. label .. '" | pbcopy')
  sbar.set(env.NAME, { label = { string = "􀉁", align = "center" } })
  sbar.delay(1, function()
    sbar.set(env.NAME, { label = { string = label, align = "right" } })
  end)
end

-- Load
function mod.load(items, icons, palette)
  mod.item = sbar.add("item", mod.properties)
  popup.attach(mod.item, palette)
  addPopupItems(mod.item, icons)

  -- wifi_change only covers Wi-Fi; the routine check catches an Ethernet cable going in or out.
  mod.item:set({ update_freq = 30 })
  mod.item:subscribe({ "wifi_change", "system_woke", "routine" }, update(items, mod.item, icons, palette))
  mod.item:subscribe("mouse.clicked", function(env)
    if env.INFO.button == "left" then
      popup.toggle(mod.item, fetchDetails)
    else
      clickMenuExtra(menu_items.wifi.ids)
    end
  end)
  mod.item:subscribe({ "mouse.entered", "mouse.exited" }, function(env)
    mod.item:set({ scroll_texts = env.SENDER == "mouse.entered" })
  end)

  for _, row in ipairs({ mod.ssid, mod.hostname, mod.ip, mod.mask, mod.router }) do
    row:subscribe("mouse.clicked", copyLabel)
  end

  return mod
end

return mod
