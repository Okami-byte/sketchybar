-- Bluetooth: blue 󰂯 when on, red 󰂲 when off. Reads state with blueutil.
-- Left or right click: the native Bluetooth menu (Control Center when it's hidden).
local mod = {}

local EVENT = "bluetooth_change"

-- Setup
function mod.setup(icons, palette)
	mod.properties = {
		position = "right",
		update_freq = 10, -- blueutil has no change notifications

		icon = {
			string = icons.bluetooth.on,
			font = { family = icons.nerd_font, style = "Regular", size = 16.0 },
			color = palette.colors.blue,
			padding_right = 0,
		},
		label = { drawing = false },
	}

	return mod
end

local function set_power_state(on, icons, palette)
	mod.item:set({
		icon = {
			string = on and icons.bluetooth.on or icons.bluetooth.off,
			color = on and palette.colors.blue or palette.colors.red,
		},
	})
end

local function update(icons, palette)
	return function()
		sbar.exec(execs.blueutil .. " -p", function(result)
			set_power_state(result:match("1") ~= nil, icons, palette)
		end)
	end
end

-- Load
function mod.load(icons, palette)
	mod.item = sbar.add("item", "bluetooth", mod.properties)

	local refresh = update(icons, palette)

	sbar.add("event", EVENT)
	mod.item:subscribe({ "routine", "forced", "system_woke", EVENT }, refresh)

	mod.item:subscribe("mouse.clicked", function()
		clickMenuExtra(menu_items.bluetooth.ids)
	end)

	refresh()
	return mod
end

return mod
