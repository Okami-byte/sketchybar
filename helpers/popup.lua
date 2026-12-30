local bar = require("bar")

local mod = {}

mod.items = {}

local function hideOthers(item)
  for name, other in pairs(mod.items) do
    if name ~= item.name then
      other:set({ popup = { drawing = false } })
    end
  end
end

function mod.hide(item)
  item:set({ popup = { drawing = false } })
end

function mod.show(item, onShow)
  hideOthers(item)
  if onShow then
    onShow()
  end
  item:set({ popup = { drawing = true } })
end

function mod.toggle(item, onShow)
  if item:query().popup.drawing == "off" then
    mod.show(item, onShow)
  else
    mod.hide(item)
  end
end

function mod.attach(item)
  mod.items[item.name] = item

  item:set({
    popup = {
      align = "center",
      blur_radius = bar.properties.blur_radius,
      background = {
        color = bar.properties.color,
        corner_radius = bar.properties.corner_radius,
        border_width = bar.properties.border_width,
        border_color = bar.properties.border_color,
      },
    },
  })

  item:subscribe({ "mouse.exited.global", "front_app_switched", "space_change" }, function(env)
    mod.hide(item)
  end)
end

function mod.row(item, title, width)
  return sbar.add("item", {
    position = "popup." .. item.name,
    icon = { align = "left", string = title, width = width / 2 },
    label = { align = "right", string = "…", width = width / 2 },
    background = { color = 0x00000000 },
  })
end

return mod
