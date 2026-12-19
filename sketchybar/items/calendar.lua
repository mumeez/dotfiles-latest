local settings = require("settings")
local colors = require("colors")

local popup_width = 210

local cal = sbar.add("item", "right.calendar", {
  position = "right",
  icon = {
    color = colors.specter,
    padding_left = 7,
    padding_right = 4,
    font = {
      family = settings.font.numbers,
      style = settings.font.style_map["Semibold"],
      size = 12.0,
    },
  },
  label = {
    color = colors.green,
    padding_left = 2,
    padding_right = 7,
    align = "right",
    font = {
      family = settings.font.numbers,
      style = settings.font.style_map["Bold"],
      size = 12.5,
    },
  },
  update_freq = 30,
  padding_left = 0,
  padding_right = 0,
  background = {
    color = colors.deep_sea,
    border_color = colors.rune,
    border_width = 1,
    corner_radius = 6,
    height = 26,
  },
  popup = { align = "right" },
})

local cal_day = sbar.add("item", "right.calendar.day", {
  position = "popup." .. cal.name,
  width = popup_width,
  align = "center",
  icon = { drawing = false },
  label = {
    string = "",
    color = colors.green,
    font = { style = settings.font.style_map["Bold"], size = 13.0 },
  },
  background = { height = 2, color = colors.benthic, y_offset = -14 },
})

local cal_full = sbar.add("item", "right.calendar.full", {
  position = "popup." .. cal.name,
  width = popup_width,
  align = "center",
  icon = { drawing = false },
  label = { string = "", color = colors.specter },
  background = { drawing = false },
})

local cal_open = sbar.add("item", "right.calendar.open", {
  position = "popup." .. cal.name,
  width = popup_width,
  align = "center",
  icon = { string = "↗", color = colors.green },
  label = { string = "Open Calendar", color = colors.green },
  background = { drawing = false },
})

cal_open:subscribe("mouse.clicked", function()
  cal:set({ popup = { drawing = false } })
  sbar.exec("open -a 'Calendar'")
end)

local function update_cal()
  local date = os.date("%m/%d"):gsub("^0", ""):gsub("/0", "/")
  local time = os.date("%I:%M %p"):gsub("^0", "")
  cal:set({ icon = date, label = time })
  cal_day:set({ label = os.date("%A") })
  cal_full:set({ label = os.date("%B %d, %Y") })
end

cal:subscribe({ "forced", "routine", "system_woke" }, update_cal)
cal:subscribe("mouse.clicked", function()
  update_cal()
  cal:set({ popup = { drawing = "toggle" } })
end)
cal:subscribe("mouse.exited.global", function()
  cal:set({ popup = { drawing = false } })
end)

sbar.add("item", "right.calendar.padding", {
  position = "right",
  width = settings.group_paddings,
})

update_cal()
