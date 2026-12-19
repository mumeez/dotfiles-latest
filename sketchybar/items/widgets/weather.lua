local icons = require("icons")
local colors = require("colors")
local settings = require("settings")

local popup_width = 230
local w_cfg = settings.weather or { name = "Your City", lat = 0.0, lon = 0.0, unit = "F" }
local unit = (w_cfg.unit == "C") and "C" or "F"
local temp_unit_param = (unit == "C") and "celsius" or "fahrenheit"
local wind_unit_param = (unit == "C") and "kmh" or "mph"
local wind_suffix = (unit == "C") and " km/h" or " mph"

local weather = sbar.add("item", "widgets.weather", {
  position = "right",
  icon = {
    string = icons.weather.cloudy,
    color = colors.teal,
    padding_left = 7,
    padding_right = 3,
    font = { size = 13.0 },
  },
  label = {
    string = "--°",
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
  update_freq = 900,
  popup = { align = "center" },
})

local w_loc = sbar.add("item", "widgets.weather.loc", {
  position = "popup." .. weather.name,
  width = popup_width,
  align = "center",
  icon = { string = icons.weather.cloudy, color = colors.teal },
  label = {
    string = w_cfg.name or "Weather",
    color = colors.specter,
    font = { style = settings.font.style_map["Bold"], size = 13.0 },
  },
  background = { height = 2, color = colors.benthic, y_offset = -14 },
})

local w_cond = sbar.add("item", "widgets.weather.cond", {
  position = "popup." .. weather.name,
  icon = { string = "Condition:", color = colors.grey, width = 95, align = "left" },
  label = { string = "--", color = colors.specter, width = 125, align = "right", max_chars = 18 },
  background = { drawing = false },
})

local w_feels = sbar.add("item", "widgets.weather.feels", {
  position = "popup." .. weather.name,
  icon = { string = "Feels like:", color = colors.grey, width = 95, align = "left" },
  label = { string = "--", color = colors.specter, width = 125, align = "right", font = { family = settings.font.numbers } },
  background = { drawing = false },
})

local w_hilo = sbar.add("item", "widgets.weather.hilo", {
  position = "popup." .. weather.name,
  icon = { string = "High / Low:", color = colors.grey, width = 95, align = "left" },
  label = { string = "--", color = colors.specter, width = 125, align = "right", font = { family = settings.font.numbers } },
  background = { drawing = false },
})

local w_humid = sbar.add("item", "widgets.weather.humid", {
  position = "popup." .. weather.name,
  icon = { string = "Humidity:", color = colors.grey, width = 95, align = "left" },
  label = { string = "--", color = colors.specter, width = 125, align = "right", font = { family = settings.font.numbers } },
  background = { drawing = false },
})

local w_wind = sbar.add("item", "widgets.weather.wind", {
  position = "popup." .. weather.name,
  icon = { string = "Wind:", color = colors.grey, width = 95, align = "left" },
  label = { string = "--", color = colors.specter, width = 125, align = "right", font = { family = settings.font.numbers } },
  background = { drawing = false },
})

local w_refresh = sbar.add("item", "widgets.weather.refresh", {
  position = "popup." .. weather.name,
  width = popup_width,
  align = "center",
  icon = { string = "↻", color = colors.green },
  label = { string = "Refresh", color = colors.green },
  background = { drawing = false },
})

-- WMO weather code -> glyph, tint, description
local function wmo_info(code)
  local c = tonumber(code) or 0
  if c == 0 then return icons.weather.clear, colors.amber, "Clear" end
  if c == 1 or c == 2 then return icons.weather.partly, colors.teal, "Partly Cloudy" end
  if c == 3 then return icons.weather.cloudy, colors.teal, "Overcast" end
  if c == 45 or c == 48 then return icons.weather.fog, colors.grey, "Fog" end
  if c >= 51 and c <= 67 then return icons.weather.rain, colors.teal, "Rain" end
  if c >= 71 and c <= 77 then return icons.weather.snow, colors.specter, "Snow" end
  if c >= 80 and c <= 82 then return icons.weather.rain, colors.teal, "Showers" end
  if c >= 95 then return icons.weather.storm, colors.pink, "Thunderstorm" end
  return icons.weather.cloudy, colors.teal, "Cloudy"
end

local function update_weather()
  local url = string.format(
    "https://api.open-meteo.com/v1/forecast?latitude=%s&longitude=%s&current=temperature_2m,apparent_temperature,relative_humidity_2m,weather_code,wind_speed_10m&daily=temperature_2m_max,temperature_2m_min&temperature_unit=%s&wind_speed_unit=%s&timezone=auto",
    tostring(w_cfg.lat or 0.0),
    tostring(w_cfg.lon or 0.0),
    temp_unit_param,
    wind_unit_param
  )

  local cmd = string.format(
    [[/opt/homebrew/bin/python3 -c '
import json, urllib.request
try:
    with urllib.request.urlopen("%s", timeout=8) as r:
        d = json.loads(r.read().decode())
    cur = d["current"]
    day = d["daily"]
    code = int(cur.get("weather_code", 0))
    temp = round(float(cur["temperature_2m"]))
    feels = round(float(cur["apparent_temperature"]))
    hi = round(float(day["temperature_2m_max"][0]))
    lo = round(float(day["temperature_2m_min"][0]))
    hum = round(float(cur.get("relative_humidity_2m", 0)))
    wind = round(float(cur.get("wind_speed_10m", 0)))
    print(f"{code}|{temp}|{feels}|{hi}/{lo}|{hum}%%|{wind}")
except Exception:
    print("ERR")
']],
    url
  )

  sbar.exec(cmd, function(result)
    result = (result or ""):gsub("%s+$", "")
    local code, temp, feels, hilo, hum, wind =
      result:match("([^|]+)|([^|]+)|([^|]+)|([^|]+)|([^|]+)|([^|]+)")
    if not temp then return end

    local glyph, tint, desc = wmo_info(code)
    weather:set({
      icon = { string = glyph, color = tint },
      label = { string = temp .. "°", color = colors.specter },
    })
    w_loc:set({ icon = { string = glyph, color = tint }, label = w_cfg.name or "Weather" })
    w_cond:set({ label = desc })
    w_feels:set({ label = feels .. "°" .. unit })
    w_hilo:set({ label = hilo .. "°" .. unit })
    w_humid:set({ label = hum })
    w_wind:set({ label = wind .. wind_suffix })
  end)
end

w_refresh:subscribe("mouse.clicked", function()
  update_weather()
end)

weather:subscribe({ "forced", "routine", "system_woke" }, update_weather)
weather:subscribe("mouse.clicked", function()
  weather:set({ popup = { drawing = "toggle" } })
end)
weather:subscribe("mouse.exited.global", function()
  weather:set({ popup = { drawing = false } })
end)

sbar.add("item", "widgets.weather.padding", {
  position = "right",
  width = settings.group_paddings,
})

update_weather()
