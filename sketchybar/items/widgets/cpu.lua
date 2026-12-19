local icons = require("icons")
local colors = require("colors")
local settings = require("settings")

sbar.exec("killall cpu_load >/dev/null 2>&1; $CONFIG_DIR/helpers/event_providers/cpu_load/bin/cpu_load cpu_update 2.0")

local popup_width = 220

local cpu = sbar.add("item", "widgets.cpu", {
  position = "right",
  icon = {
    string = icons.cpu,
    color = colors.green,
    padding_left = 7,
    padding_right = 3,
    font = { size = 13.0 },
  },
  label = {
    string = "--%",
    color = colors.specter,
    padding_left = 0,
    padding_right = 7,
    font = {
      family = settings.font.numbers,
      style = settings.font.style_map["Semibold"],
      size = 12.0,
    },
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
  popup = { align = "center" },
})

sbar.add("item", "widgets.cpu.header", {
  position = "popup." .. cpu.name,
  width = popup_width,
  align = "center",
  icon = { string = icons.cpu, color = colors.green },
  label = {
    string = "CPU",
    color = colors.specter,
    font = { style = settings.font.style_map["Bold"], size = 13.0 },
  },
  background = { height = 2, color = colors.benthic, y_offset = -14 },
})

local cpu_total = sbar.add("item", "widgets.cpu.total", {
  position = "popup." .. cpu.name,
  icon = { string = "Total:", color = colors.grey, width = 95, align = "left" },
  label = { string = "--%", color = colors.green, width = 115, align = "right", font = { family = settings.font.numbers } },
  background = { drawing = false },
})

local cpu_user = sbar.add("item", "widgets.cpu.user", {
  position = "popup." .. cpu.name,
  icon = { string = "User:", color = colors.grey, width = 95, align = "left" },
  label = { string = "--%", color = colors.specter, width = 115, align = "right", font = { family = settings.font.numbers } },
  background = { drawing = false },
})

local cpu_sys = sbar.add("item", "widgets.cpu.sys", {
  position = "popup." .. cpu.name,
  icon = { string = "System:", color = colors.grey, width = 95, align = "left" },
  label = { string = "--%", color = colors.specter, width = 115, align = "right", font = { family = settings.font.numbers } },
  background = { drawing = false },
})

local cpu_top = sbar.add("item", "widgets.cpu.top", {
  position = "popup." .. cpu.name,
  icon = { string = "Top:", color = colors.grey, width = 60, align = "left" },
  label = { string = "--", color = colors.amber, width = 150, align = "right", max_chars = 18 },
  background = { drawing = false },
})

local cpu_open = sbar.add("item", "widgets.cpu.open", {
  position = "popup." .. cpu.name,
  width = popup_width,
  align = "center",
  icon = { string = "↗", color = colors.green },
  label = { string = "Activity Monitor", color = colors.green },
  background = { drawing = false },
})

cpu_open:subscribe("mouse.clicked", function()
  cpu:set({ popup = { drawing = false } })
  sbar.exec("open -a 'Activity Monitor'")
end)

cpu:subscribe("cpu_update", function(env)
  local load = tonumber(env.total_load) or 0
  local color = colors.green
  if load >= 75 then
    color = colors.pink
  elseif load >= 40 then
    color = colors.amber
  end

  cpu:set({
    icon = { color = color },
    label = { string = load .. "%", color = colors.specter },
  })
  cpu_total:set({ label = { string = load .. "%", color = color } })
  if env.user_load then cpu_user:set({ label = env.user_load .. "%" }) end
  if env.sys_load then cpu_sys:set({ label = env.sys_load .. "%" }) end
end)

cpu:subscribe("mouse.clicked", function()
  local is_off = cpu:query().popup.drawing == "off"
  cpu:set({ popup = { drawing = "toggle" } })
  if is_off then
    sbar.exec("ps -Arco %cpu=,comm= | head -n 1 | awk '{printf \"%s (%.0f%%)\", $2, $1}'", function(out)
      local top = (out or ""):gsub("%s+$", "")
      cpu_top:set({ label = top ~= "" and top or "--" })
    end)
  end
end)

cpu:subscribe("mouse.exited.global", function()
  cpu:set({ popup = { drawing = false } })
end)

sbar.add("item", "widgets.cpu.padding", {
  position = "right",
  width = settings.group_paddings,
})
