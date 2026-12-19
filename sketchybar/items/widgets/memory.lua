local icons = require("icons")
local colors = require("colors")
local settings = require("settings")

local popup_width = 220

local memory = sbar.add("item", "widgets.memory", {
  position = "right",
  icon = {
    string = icons.memory,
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
  update_freq = 5,
  popup = { align = "center" },
})

sbar.add("item", "widgets.memory.header", {
  position = "popup." .. memory.name,
  width = popup_width,
  align = "center",
  icon = { string = icons.memory, color = colors.green },
  label = {
    string = "Memory",
    color = colors.specter,
    font = { style = settings.font.style_map["Bold"], size = 13.0 },
  },
  background = { height = 2, color = colors.benthic, y_offset = -14 },
})

local mem_used = sbar.add("item", "widgets.memory.used", {
  position = "popup." .. memory.name,
  icon = { string = "Used:", color = colors.grey, width = 100, align = "left" },
  label = { string = "--", color = colors.specter, width = 110, align = "right", font = { family = settings.font.numbers } },
  background = { drawing = false },
})

local mem_active = sbar.add("item", "widgets.memory.active", {
  position = "popup." .. memory.name,
  icon = { string = "Active:", color = colors.grey, width = 100, align = "left" },
  label = { string = "--", color = colors.specter, width = 110, align = "right", font = { family = settings.font.numbers } },
  background = { drawing = false },
})

local mem_wired = sbar.add("item", "widgets.memory.wired", {
  position = "popup." .. memory.name,
  icon = { string = "Wired:", color = colors.grey, width = 100, align = "left" },
  label = { string = "--", color = colors.specter, width = 110, align = "right", font = { family = settings.font.numbers } },
  background = { drawing = false },
})

local mem_comp = sbar.add("item", "widgets.memory.comp", {
  position = "popup." .. memory.name,
  icon = { string = "Compressed:", color = colors.grey, width = 100, align = "left" },
  label = { string = "--", color = colors.specter, width = 110, align = "right", font = { family = settings.font.numbers } },
  background = { drawing = false },
})

local mem_swap = sbar.add("item", "widgets.memory.swap", {
  position = "popup." .. memory.name,
  icon = { string = "Swap:", color = colors.grey, width = 100, align = "left" },
  label = { string = "--", color = colors.specter, width = 110, align = "right", font = { family = settings.font.numbers } },
  background = { drawing = false },
})

local mem_open = sbar.add("item", "widgets.memory.open", {
  position = "popup." .. memory.name,
  width = popup_width,
  align = "center",
  icon = { string = "↗", color = colors.green },
  label = { string = "Activity Monitor", color = colors.green },
  background = { drawing = false },
})

mem_open:subscribe("mouse.clicked", function()
  memory:set({ popup = { drawing = false } })
  sbar.exec("open -a 'Activity Monitor'")
end)

local mem_py = [[/opt/homebrew/bin/python3 -c '
import re, subprocess

total = int(subprocess.check_output(["sysctl", "-n", "hw.memsize"], text=True).strip())
vm = subprocess.check_output(["vm_stat"], text=True)
ps_m = re.search(r"page size of (\d+) bytes", vm)
ps = int(ps_m.group(1)) if ps_m else 16384

def pages(key):
    m = re.search(rf"{re.escape(key)}:\s+(\d+)", vm)
    return int(m.group(1)) * ps if m else 0

active = pages("Pages active")
wired = pages("Pages wired down")
comp = pages("Pages occupied by compressor")
used = active + wired + comp
pct = round((used / total) * 100) if total else 0

swap_out = subprocess.check_output(["sysctl", "-n", "vm.swapusage"], text=True)
sm = re.search(r"used\s*=\s*([0-9.]+[A-Za-z]+)", swap_out)
swap = sm.group(1) if sm else "0M"

gb = 1024 ** 3
print(f"{pct}|{used/gb:.1f}/{total/gb:.0f} GB|{active/gb:.1f} GB|{wired/gb:.1f} GB|{comp/gb:.1f} GB|{swap}")
']]

local function update_memory()
  sbar.exec(mem_py, function(result)
    result = (result or ""):gsub("%s+$", "")
    local pct_s, used_s, act_s, wir_s, cmp_s, swp_s = result:match("([^|]+)|([^|]+)|([^|]+)|([^|]+)|([^|]+)|([^|]+)")
    local pct = tonumber(pct_s)
    if not pct then return end

    local color = colors.green
    if pct >= 85 then
      color = colors.pink
    elseif pct >= 65 then
      color = colors.amber
    end

    memory:set({
      icon = { color = color },
      label = { string = pct .. "%", color = colors.specter },
    })
    mem_used:set({ label = { string = used_s, color = color } })
    mem_active:set({ label = act_s })
    mem_wired:set({ label = wir_s })
    mem_comp:set({ label = cmp_s })
    mem_swap:set({ label = swp_s })
  end)
end

memory:subscribe({ "forced", "routine", "system_woke" }, update_memory)
memory:subscribe("mouse.clicked", function()
  update_memory()
  memory:set({ popup = { drawing = "toggle" } })
end)
memory:subscribe("mouse.exited.global", function()
  memory:set({ popup = { drawing = false } })
end)

sbar.add("item", "widgets.memory.padding", {
  position = "right",
  width = settings.group_paddings,
})

update_memory()
