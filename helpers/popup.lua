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

function mod.attach(item, palette)
  mod.items[item.name] = item

  item:set({
    popup = {
      align = "center",
      background = {
        color = palette.popup.background,
        corner_radius = 10,
        border_width = 1,
        border_color = palette.zone.border,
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
