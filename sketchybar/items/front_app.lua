local colors = require("colors")
local settings = require("settings")

local front_app = sbar.add("item", "front_app", {
  position = "left",
  display = "active",
  icon = { drawing = false },
  label = {
    color = colors.green,
    font = {
      family = settings.font.text,
      style = settings.font.style_map["Bold"],
      size = 12.5,
    },
    padding_left = 4,
    padding_right = 6,
    max_chars = 24,
  },
  background = { drawing = false },
  updates = true,
})

front_app:subscribe("front_app_switched", function(env)
  front_app:set({ label = { string = env.INFO } })
end)

front_app:subscribe("mouse.clicked", function()
  sbar.trigger("swap_menus_and_spaces")
end)

sbar.add("item", "front_app.padding", {
  position = "left",
  width = settings.group_paddings,
})
