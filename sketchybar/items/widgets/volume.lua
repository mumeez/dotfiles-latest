local colors = require("colors")
local icons = require("icons")
local settings = require("settings")

local popup_width = 230

local volume_percent = sbar.add("item", "widgets.volume1", {
  position = "right",
  icon = { drawing = false },
  label = {
    string = "??%",
    color = colors.specter,
    padding_left = 0,
    padding_right = 7,
    font = {
      family = settings.font.numbers,
      style = settings.font.style_map["Semibold"],
      size = 12.0,
    },
  },
  background = { drawing = false },
  padding_left = 0,
  padding_right = 0,
})

local volume_icon = sbar.add("item", "widgets.volume2", {
  position = "right",
  padding_left = 0,
  padding_right = 0,
  icon = { drawing = false },
  label = {
    string = icons.volume._100,
    color = colors.specter,
    padding_left = 7,
    padding_right = 3,
    font = {
      style = settings.font.style_map["Regular"],
      size = 13.5,
    },
  },
  background = { drawing = false },
})

local volume_bracket = sbar.add("bracket", "widgets.volume.bracket", {
  volume_icon.name,
  volume_percent.name,
}, {
  background = {
    color = colors.deep_sea,
    border_color = colors.benthic,
    border_width = 1,
    corner_radius = 6,
    height = 26,
  },
  popup = { align = "right" },
})

sbar.add("item", "widgets.volume.padding", {
  position = "right",
  width = settings.group_paddings,
})

local volume_slider = sbar.add("slider", "widgets.volume.slider", popup_width, {
  position = "popup." .. volume_bracket.name,
  slider = {
    highlight_color = colors.green,
    background = {
      height = 6,
      corner_radius = 3,
      color = colors.benthic,
    },
    knob = {
      string = "􀀁",
      color = colors.specter,
      drawing = true,
    },
  },
  background = { color = colors.benthic, height = 2, y_offset = -20 },
  click_script = 'osascript -e "set volume output volume $PERCENTAGE"',
})

volume_percent:subscribe("volume_change", function(env)
  local volume = tonumber(env.INFO) or 0
  local icon = icons.volume._0
  local icon_color = colors.specter
  if volume > 60 then
    icon = icons.volume._100
  elseif volume > 30 then
    icon = icons.volume._66
  elseif volume > 10 then
    icon = icons.volume._33
  elseif volume > 0 then
    icon = icons.volume._10
  else
    icon_color = colors.hadal
  end

  volume_icon:set({ label = { string = icon, color = icon_color } })
  volume_percent:set({ label = volume .. "%" })
  volume_slider:set({ slider = { percentage = volume } })
end)

local function volume_collapse_details()
  local drawing = volume_bracket:query().popup.drawing == "on"
  if not drawing then return end
  volume_bracket:set({ popup = { drawing = false } })
  sbar.remove("/volume.device\\..*/")
end

local function volume_toggle_details(env)
  if env.BUTTON == "right" then
    sbar.exec("open /System/Library/PreferencePanes/Sound.prefpane")
    return
  end

  local should_draw = volume_bracket:query().popup.drawing == "off"
  if should_draw then
    volume_bracket:set({ popup = { drawing = true } })
    sbar.exec("SwitchAudioSource -t output -c", function(result)
      local current = (result or ""):gsub("%s+$", "")
      sbar.exec("SwitchAudioSource -a -t output", function(available)
        local counter = 0
        for device in string.gmatch(available or "", "[^\r\n]+") do
          local color = (current == device) and colors.green or colors.grey
          sbar.add("item", "volume.device." .. counter, {
            position = "popup." .. volume_bracket.name,
            width = popup_width,
            align = "center",
            label = { string = device, color = color },
            background = { drawing = false },
            click_script = 'SwitchAudioSource -s "' .. device .. '" && sketchybar --set /volume.device\\..*/ label.color=' .. colors.grey .. ' --set $NAME label.color=' .. colors.green,
          })
          counter = counter + 1
        end
      end)
    end)
  else
    volume_collapse_details()
  end
end

local function volume_scroll(env)
  local delta = env.INFO.delta
  if not (env.INFO.modifier == "ctrl") then delta = delta * 5.0 end
  sbar.exec('osascript -e "set volume output volume (output volume of (get volume settings) + ' .. delta .. ')"')
end

volume_icon:subscribe("mouse.clicked", volume_toggle_details)
volume_icon:subscribe("mouse.scrolled", volume_scroll)
volume_percent:subscribe("mouse.clicked", volume_toggle_details)
volume_percent:subscribe("mouse.exited.global", volume_collapse_details)
volume_percent:subscribe("mouse.scrolled", volume_scroll)
