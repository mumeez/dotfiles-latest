local settings = require("settings")
local colors = require("colors")

-- Abyssal Dock defaults: crisp rounded-square tiles (corner_radius = 6, no pills)
sbar.default({
  updates = "when_shown",
  icon = {
    font = {
      family = settings.font.text,
      style = settings.font.style_map["Bold"],
      size = 13.5,
    },
    color = colors.specter,
    padding_left = settings.paddings,
    padding_right = settings.paddings,
    background = { image = { corner_radius = 6 } },
  },
  label = {
    font = {
      family = settings.font.text,
      style = settings.font.style_map["Semibold"],
      size = 12.5,
    },
    color = colors.specter,
    padding_left = settings.paddings,
    padding_right = settings.paddings,
  },
  background = {
    height = 26,
    corner_radius = 6,
    border_width = 1,
    border_color = colors.benthic,
    image = {
      corner_radius = 5,
      border_color = colors.benthic,
      border_width = 0,
    },
  },
  popup = {
    background = {
      border_width = 1,
      corner_radius = 8,
      border_color = colors.popup.border,
      color = colors.popup.bg,
      shadow = { drawing = true },
    },
    blur_radius = 30,
  },
  padding_left = 4,
  padding_right = 4,
  scroll_texts = true,
})
