local icons = require("icons")
local colors = require("colors")
local settings = require("settings")

local popup_width = 210

local battery = sbar.add("item", "widgets.battery", {
  position = "right",
  icon = {
    font = {
      style = settings.font.style_map["Regular"],
      size = 16.0,
    },
    padding_left = 7,
    padding_right = 3,
  },
  label = {
    font = {
      family = settings.font.numbers,
      style = settings.font.style_map["Semibold"],
      size = 12.0,
    },
    color = colors.specter,
    padding_left = 0,
    padding_right = 7,
  },
  background = {
    color = colors.deep_sea,
    border_color = colors.benthic,
    border_width = 1,
    corner_radius = 6,
    height = 26,
  },
  padding_left = 0,
  padding_right = 0,
  update_freq = 120,
  popup = { align = "right" },
})

local batt_header = sbar.add("item", "widgets.battery.header", {
  position = "popup." .. battery.name,
  width = popup_width,
  align = "center",
  icon = { string = icons.battery.charging, color = colors.green },
  label = {
    string = "Battery",
    color = colors.specter,
    font = { style = settings.font.style_map["Bold"], size = 13.0 },
  },
  background = { height = 2, color = colors.benthic, y_offset = -14 },
})

local power_source = sbar.add("item", "widgets.battery.source", {
  position = "popup." .. battery.name,
  icon = { string = "Source:", color = colors.grey, width = 100, align = "left" },
  label = { string = "--", color = colors.specter, width = 100, align = "right" },
  background = { drawing = false },
})

local remaining_time = sbar.add("item", "widgets.battery.remaining", {
  position = "popup." .. battery.name,
  icon = { string = "Remaining:", color = colors.grey, width = 100, align = "left" },
  label = { string = "--", color = colors.specter, width = 100, align = "right", font = { family = settings.font.numbers } },
  background = { drawing = false },
})

local batt_cycles = sbar.add("item", "widgets.battery.cycles", {
  position = "popup." .. battery.name,
  icon = { string = "Cycles:", color = colors.grey, width = 100, align = "left" },
  label = { string = "--", color = colors.specter, width = 100, align = "right", font = { family = settings.font.numbers } },
  background = { drawing = false },
})

local function update_battery()
  sbar.exec("pmset -g batt", function(batt_info)
    local icon = "!"
    local label = "?"
    local found, _, charge = batt_info:find("(%d+)%%")
    if found then
      charge = tonumber(charge)
      label = charge .. "%"
    end

    local color = colors.green
    local charging = batt_info:find("AC Power") ~= nil

    if charging then
      icon = icons.battery.charging
      color = colors.green
    else
      if found and charge > 80 then
        icon = icons.battery._100
      elseif found and charge > 60 then
        icon = icons.battery._75
      elseif found and charge > 35 then
        icon = icons.battery._50
      elseif found and charge > 15 then
        icon = icons.battery._25
        color = colors.amber
      else
        icon = icons.battery._0
        color = colors.pink
      end
    end

    battery:set({
      icon = { string = icon, color = color },
      label = { string = label, color = colors.specter },
    })

    power_source:set({ label = charging and "AC Power" or "Battery" })
    local rem_found, _, remaining = batt_info:find(" (%d+:%d+) remaining")
    remaining_time:set({ label = rem_found and (remaining .. "h") or (charging and "Charging" or "Calculating") })
  end)
end

battery:subscribe({ "forced", "routine", "power_source_change", "system_woke" }, update_battery)

battery:subscribe("mouse.clicked", function()
  local is_off = battery:query().popup.drawing == "off"
  battery:set({ popup = { drawing = "toggle" } })
  if is_off then
    update_battery()
    sbar.exec("system_profiler SPPowerDataType | awk '/Cycle Count/{print $3}'", function(out)
      local c = (out or ""):gsub("%s+", "")
      batt_cycles:set({ label = c ~= "" and c or "--" })
    end)
  end
end)

battery:subscribe("mouse.exited.global", function()
  battery:set({ popup = { drawing = false } })
end)

sbar.add("item", "widgets.battery.padding", {
  position = "right",
  width = settings.group_paddings,
})

update_battery()
