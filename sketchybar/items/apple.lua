local colors = require("colors")
local icons = require("icons")
local settings = require("settings")

-- Apple logo (macOS Apple menu)
local apple = sbar.add("item", "left.apple", {
  position = "left",
  icon = {
    font = { size = 15.0 },
    string = icons.apple,
    padding_left = 7,
    padding_right = 5,
    color = colors.green,
  },
  label = { drawing = false },
  background = { drawing = false },
  padding_left = 0,
  padding_right = 0,
  click_script = "$CONFIG_DIR/helpers/menus/bin/menus -s 0",
})

-- Applications launcher (Tinycast on left-click, quick-apps popup on right-click)
local launcher = sbar.add("item", "left.launcher", {
  position = "left",
  icon = {
    font = { size = 14.0 },
    string = icons.launcher,
    padding_left = 4,
    padding_right = 7,
    color = colors.specter,
  },
  label = { drawing = false },
  background = { drawing = false },
  padding_left = 0,
  padding_right = 0,
  popup = { align = "left" },
})

local quick_apps = {
  { name = "Tinycast",         cmd = 'open -a "' .. (settings.launcher_app or "Tinycast") .. '"' },
  { name = "Finder",           cmd = 'open -a "Finder"' },
  { name = "Activity Monitor", cmd = 'open -a "Activity Monitor"' },
  { name = "Midas",            cmd = 'open -a "Midas"' },
  { name = "System Settings",  cmd = 'open -a "System Settings"' },
}

for i, app in ipairs(quick_apps) do
  local row = sbar.add("item", "left.launcher.app." .. i, {
    position = "popup." .. launcher.name,
    width = 165,
    icon = {
      string = "›",
      color = colors.green,
      padding_left = 8,
      padding_right = 6,
    },
    label = {
      string = app.name,
      color = colors.specter,
      align = "left",
    },
    background = { drawing = false },
  })
  row:subscribe("mouse.clicked", function()
    launcher:set({ popup = { drawing = false } })
    sbar.exec(app.cmd)
  end)
end

launcher:subscribe("mouse.entered", function()
  launcher:set({ icon = { color = colors.green } })
end)

launcher:subscribe("mouse.exited", function()
  launcher:set({ icon = { color = colors.specter } })
end)

launcher:subscribe("mouse.exited.global", function()
  launcher:set({ popup = { drawing = false } })
end)

launcher:subscribe("mouse.clicked", function(env)
  if env.BUTTON == "right" then
    launcher:set({ popup = { drawing = "toggle" } })
  else
    launcher:set({ popup = { drawing = false } })
    sbar.exec('open -a "' .. (settings.launcher_app or "Tinycast") .. '"')
  end
end)

-- Unified Abyssal Dock tile around Apple + Launcher (Forgotten Rune border to mirror clock)
sbar.add("bracket", "left.apple.bracket", { apple.name, launcher.name }, {
  background = {
    color = colors.deep_sea,
    border_color = colors.rune,
    border_width = 1,
    corner_radius = 6,
    height = 26,
  },
})

sbar.add("item", "left.apple.padding", {
  position = "left",
  width = settings.group_paddings,
})
