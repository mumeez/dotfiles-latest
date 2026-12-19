return {
  paddings = 3,
  group_paddings = 4,

  icons = "sf-symbols", -- alternatively available: NerdFont

  -- Weather configuration (set your Open-Meteo coordinates)
  weather = {
    name = "Your City",
    lat = 0.0,
    lon = 0.0,
    unit = "F", -- "F" or "C"
  },

  -- App launcher invoked by clicking the launcher icon next to the Apple logo
  launcher_app = "Tinycast",

  -- Font configuration for SF Pro and SF Mono
  font = require("helpers.default_font"),
}
