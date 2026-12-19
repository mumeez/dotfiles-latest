local colors = require("colors")
local icons = require("icons")
local settings = require("settings")

local popup_width = 230

local function usage_color(pct)
  if not pct then return colors.hadal end
  if pct >= 80 then
    return colors.pink
  elseif pct >= 50 then
    return colors.amber
  else
    return colors.green
  end
end

-- Shared Midas JSON reader for both gemini.json and codex.json
local midas_py = [[/opt/homebrew/bin/python3 -c '
import json, os
from datetime import datetime, timezone

base = os.path.expanduser("~/Library/Application Support/com.designprism.midas/history")
now = datetime.now(timezone.utc)

def fmt_delta(iso):
    if not iso: return "--"
    try:
        dt = datetime.fromisoformat(iso.replace("Z", "+00:00"))
        secs = int((dt - now).total_seconds())
        if secs <= 0: return "now"
        d, rem = divmod(secs, 86400)
        h, rem = divmod(rem, 3600)
        m = rem // 60
        if d > 0: return f"{d}d {h}h"
        if h > 0: return f"{h}h {m}m"
        return f"{m}m"
    except Exception:
        return "--"

def read_provider(fname):
    path = os.path.join(base, fname)
    if not os.path.exists(path):
        return "-1|--|-1|--"
    try:
        with open(path) as f:
            data = json.load(f)
        accounts = data.get("accounts", {})
        key = data.get("preferredAccountKey")
        if not key or key not in accounts:
            key = next(iter(accounts), None)
        if not key:
            return "-1|--|-1|--"
        out = {"session": (-1, "--"), "weekly": (-1, "--")}
        for bucket in accounts.get(key, []):
            name = bucket.get("name")
            entries = bucket.get("entries") or []
            if name in out and entries:
                latest = entries[-1]
                out[name] = (round(float(latest.get("usedPercent", 0))), fmt_delta(latest.get("resetsAt")))
        sp, sr = out["session"]
        wp, wr = out["weekly"]
        return f"{sp}|{sr}|{wp}|{wr}"
    except Exception:
        return "-1|--|-1|--"

print("gemini|" + read_provider("gemini.json"))
print("codex|" + read_provider("codex.json"))
']]

-- ============================================================================
-- GEMINI USAGE (via Midas)
-- ============================================================================
local midas = sbar.add("item", "left.ai.midas", {
  position = "left",
  icon = {
    string = icons.ai,
    color = colors.green,
    padding_left = 7,
    padding_right = 3,
    font = { size = 12.5 },
  },
  label = {
    string = "--%",
    color = colors.specter,
    padding_left = 0,
    padding_right = 5,
    font = {
      family = settings.font.numbers,
      style = settings.font.style_map["Semibold"],
      size = 12.0,
    },
  },
  background = { drawing = false },
  padding_left = 0,
  padding_right = 0,
  update_freq = 60,
  popup = { align = "left" },
})

-- ============================================================================
-- CHATGPT / CODEX USAGE (via Midas)
-- ============================================================================
local chatgpt = sbar.add("item", "left.ai.chatgpt", {
  position = "left",
  icon = {
    string = "◎",
    color = colors.teal,
    padding_left = 3,
    padding_right = 3,
    font = { size = 12.0 },
  },
  label = {
    string = "--%",
    color = colors.specter,
    padding_left = 0,
    padding_right = 5,
    font = {
      family = settings.font.numbers,
      style = settings.font.style_map["Semibold"],
      size = 12.0,
    },
  },
  background = { drawing = false },
  padding_left = 0,
  padding_right = 0,
  popup = { align = "left" },
})

-- Combined AI Usage Popup (attached to left.ai.midas, toggled by either Gemini or ChatGPT)
sbar.add("item", "left.ai.midas.header", {
  position = "popup." .. midas.name,
  width = popup_width,
  align = "center",
  icon = { string = icons.ai, color = colors.green },
  label = {
    string = "AI Usage (Midas)",
    color = colors.specter,
    font = { style = settings.font.style_map["Bold"], size = 13.0 },
  },
  background = { height = 2, color = colors.benthic, y_offset = -14 },
})

local gem_session = sbar.add("item", "left.ai.midas.session", {
  position = "popup." .. midas.name,
  icon = { string = "✦ Gemini 5h:", color = colors.grey, width = 120, align = "left" },
  label = { string = "--%", color = colors.green, width = 100, align = "right", font = { family = settings.font.numbers } },
  background = { drawing = false },
})

local gem_weekly = sbar.add("item", "left.ai.midas.weekly", {
  position = "popup." .. midas.name,
  icon = { string = "✦ Gemini 7d:", color = colors.grey, width = 120, align = "left" },
  label = { string = "--%", color = colors.green, width = 100, align = "right", font = { family = settings.font.numbers } },
  background = { drawing = false },
})

local gpt_session = sbar.add("item", "left.ai.chatgpt.session", {
  position = "popup." .. midas.name,
  icon = { string = "◎ ChatGPT 5h:", color = colors.grey, width = 120, align = "left" },
  label = { string = "--%", color = colors.green, width = 100, align = "right", font = { family = settings.font.numbers } },
  background = { drawing = false },
})

local gpt_weekly = sbar.add("item", "left.ai.chatgpt.weekly", {
  position = "popup." .. midas.name,
  icon = { string = "◎ ChatGPT 7d:", color = colors.grey, width = 120, align = "left" },
  label = { string = "--%", color = colors.green, width = 100, align = "right", font = { family = settings.font.numbers } },
  background = { drawing = false },
})

local midas_open = sbar.add("item", "left.ai.midas.open", {
  position = "popup." .. midas.name,
  width = popup_width,
  align = "center",
  icon = { string = "↗", color = colors.green },
  label = { string = "Open Midas", color = colors.green },
  background = { drawing = false },
})

midas_open:subscribe("mouse.clicked", function()
  midas:set({ popup = { drawing = false } })
  sbar.exec('open -a "Midas"')
end)

local function update_midas()
  sbar.exec(midas_py, function(result)
    for line in (result or ""):gmatch("[^\r\n]+") do
      local prov, s_pct, s_rst, w_pct, w_rst = line:match("([^|]+)|([^|]+)|([^|]+)|([^|]+)|([^|]+)")
      local sp = tonumber(s_pct)
      local wp = tonumber(w_pct)

      if prov == "gemini" then
        if sp and sp >= 0 then
          local sc, wc = usage_color(sp), usage_color(wp)
          midas:set({ icon = { color = sc }, label = { string = sp .. "%", color = colors.specter } })
          gem_session:set({ label = { string = sp .. "% (" .. s_rst .. ")", color = sc } })
          if wp and wp >= 0 then
            gem_weekly:set({ label = { string = wp .. "% (" .. w_rst .. ")", color = wc } })
          end
        else
          midas:set({ icon = { color = colors.hadal }, label = { string = "--%", color = colors.hadal } })
        end
      elseif prov == "codex" then
        if sp and sp >= 0 then
          local sc = (sp >= 80) and colors.pink or ((sp >= 50) and colors.amber or colors.teal)
          local wc = usage_color(wp)
          chatgpt:set({ icon = { color = sc }, label = { string = sp .. "%", color = colors.specter } })
          gpt_session:set({ label = { string = sp .. "% (" .. s_rst .. ")", color = sc } })
          if wp and wp >= 0 then
            gpt_weekly:set({ label = { string = wp .. "% (" .. w_rst .. ")", color = wc } })
          end
        else
          chatgpt:set({ icon = { color = colors.hadal }, label = { string = "--%", color = colors.hadal } })
        end
      end
    end
  end)
end

local function toggle_midas_popup()
  update_midas()
  midas:set({ popup = { drawing = "toggle" } })
end

midas:subscribe({ "forced", "routine", "system_woke" }, update_midas)
midas:subscribe("mouse.clicked", toggle_midas_popup)
chatgpt:subscribe("mouse.clicked", toggle_midas_popup)
midas:subscribe("mouse.exited.global", function()
  midas:set({ popup = { drawing = false } })
end)

-- ============================================================================
-- ACTIVE AGENTS MONITOR (Rex + Antigravity / OpenCode / Claude / Codex)
-- ============================================================================
local home = os.getenv("HOME")
local rex_icon_on = home .. "/.config/sketchybar/helpers/rex_on.png"
local rex_icon_off = home .. "/.config/sketchybar/helpers/rex_off.png"

local agents_icon = sbar.add("item", "left.ai.agents.icon", {
  position = "left",
  width = 16,
  padding_left = 3,
  padding_right = 2,
  icon = { drawing = false },
  label = { drawing = false },
  background = {
    drawing = true,
    color = colors.transparent,
    border_width = 0,
    image = {
      string = rex_icon_off,
      drawing = true,
      scale = 0.11,
    },
  },
})

local agents = sbar.add("item", "left.ai.agents", {
  position = "left",
  icon = { drawing = false },
  label = {
    string = "0",
    color = colors.grey,
    padding_left = 1,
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
  update_freq = 10,
  popup = { align = "left" },
})

sbar.add("item", "left.ai.agents.header", {
  position = "popup." .. agents.name,
  width = popup_width,
  align = "center",
  icon = { drawing = false },
  label = {
    string = "Rex & Active Agents",
    color = colors.green,
    font = { style = settings.font.style_map["Bold"], size = 13.0 },
  },
  background = { height = 2, color = colors.benthic, y_offset = -14 },
})

local agents_py = [[/opt/homebrew/bin/python3 -c '
import json, os, subprocess

rows = []
rex_bin = os.path.expanduser("~/.local/bin/rex")

# 1. Rex sessions & blocks
if os.path.exists(rex_bin):
    try:
        s_out = subprocess.check_output([rex_bin, "ls", "--json"], text=True, stderr=subprocess.DEVNULL, timeout=3)
        sessions = json.loads(s_out).get("sessions", [])
        b_out = subprocess.check_output([rex_bin, "block", "ls", "--json"], text=True, stderr=subprocess.DEVNULL, timeout=3)
        blocks = json.loads(b_out).get("blocks", [])
        for s in sessions:
            label = s.get("label") or s.get("session_id", "rex")
            unit = "pane" if len(blocks) == 1 else "panes"
            rows.append(f"rex|{label} ({len(blocks)} {unit})|")
        for b in blocks:
            blabel = b.get("label") or "pane"
            bid = b.get("block_id") or ""
            if blabel.lower() not in ("shell", "zsh", "bash"):
                rows.append(f"rex_block|Rex: {blabel}|{bid}")
    except Exception:
        pass

# 2. Active AI agent processes across the machine
try:
    out = subprocess.check_output(["ps", "-axo", "comm="], text=True, stderr=subprocess.DEVNULL)
    names = [line.strip().split("/")[-1] for line in out.splitlines() if line.strip()]
    targets = [
        ("Antigravity", lambda n: n in ("Antigravity", "antigravity")),
        ("OpenCode",    lambda n: n == "opencode"),
        ("Claude",      lambda n: n == "claude"),
        ("Codex",       lambda n: n == "codex"),
        ("Freebuff",    lambda n: n == "freebuff"),
        ("Gemini CLI",  lambda n: n == "gemini"),
    ]
    for label, pred in targets:
        cnt = sum(1 for n in names if pred(n))
        if cnt > 0:
            rows.append(f"agent|{label} ({cnt})|")
except Exception:
    pass

print(f"{len(rows)}")
for r in rows:
    print(r)
']]

local function collapse_agents()
  if agents:query().popup.drawing == "on" then
    agents:set({ popup = { drawing = false } })
    sbar.remove("/left.ai.agents.row\\..*/")
  end
end

local function update_agents(populate_popup)
  sbar.exec(agents_py, function(result)
    local lines = {}
    for line in (result or ""):gmatch("[^\r\n]+") do
      table.insert(lines, line)
    end
    local count = tonumber(lines[1]) or 0

    if count > 0 then
      agents_icon:set({ background = { image = { string = rex_icon_on } } })
      agents:set({
        label = { string = tostring(count), color = colors.specter },
      })
    else
      agents_icon:set({ background = { image = { string = rex_icon_off } } })
      agents:set({
        label = { string = "0", color = colors.grey },
      })
    end

    if populate_popup then
      sbar.remove("/left.ai.agents.row\\..*/")
      if count == 0 then
        sbar.add("item", "left.ai.agents.row.empty", {
          position = "popup." .. agents.name,
          width = popup_width,
          align = "center",
          icon = { drawing = false },
          label = { string = "No active Rex / AI agents", color = colors.grey },
          background = { drawing = false },
        })
      else
        for i = 2, #lines do
          local kind, label_txt, target_id = lines[i]:match("([^|]+)|([^|]+)|(.*)")
          if kind and label_txt then
            local dot_color = (kind == "rex" or kind == "rex_block") and colors.teal or colors.green
            local row = sbar.add("item", "left.ai.agents.row." .. i, {
              position = "popup." .. agents.name,
              icon = { string = "●", color = dot_color, width = 18, font = { size = 9.0 } },
              label = { string = label_txt, color = colors.specter, width = popup_width - 28, align = "left", max_chars = 24 },
              background = { drawing = false },
            })
            row:subscribe("mouse.clicked", function()
              collapse_agents()
              if kind == "rex_block" and target_id ~= "" then
                sbar.exec("~/.local/bin/rex focus " .. target_id .. " && open -a 'Rex'")
              elseif kind == "rex" then
                sbar.exec("open -a 'Rex'")
              elseif label_txt:find("Antigravity") then
                sbar.exec('open -a "Antigravity"')
              end
            end)
          end
        end
      end
    end
  end)
end

agents:subscribe({ "forced", "routine", "system_woke" }, function()
  update_agents(false)
end)

local function toggle_agents_popup()
  local is_open = agents:query().popup.drawing == "on"
  if is_open then
    collapse_agents()
  else
    agents:set({ popup = { drawing = true } })
    update_agents(true)
  end
end

agents:subscribe("mouse.clicked", toggle_agents_popup)
agents_icon:subscribe("mouse.clicked", toggle_agents_popup)
agents:subscribe("mouse.exited.global", collapse_agents)

-- Unified Abyssal Dock tile for Gemini + ChatGPT (Midas) + Rex / Active Agents
sbar.add("bracket", "left.ai.bracket", {
  midas.name,
  chatgpt.name,
  agents_icon.name,
  agents.name,
}, {
  background = {
    color = colors.deep_sea,
    border_color = colors.benthic,
    border_width = 1,
    corner_radius = 6,
    height = 26,
  },
})

update_midas()
update_agents(false)
