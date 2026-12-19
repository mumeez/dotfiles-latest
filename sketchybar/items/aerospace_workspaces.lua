-- ~/.config/sketchybar/items/aerospace_workspaces.lua
--
-- AeroSpace Workspace Integration for SketchyBar (Eldritch Abyss — Abyssal Dock)
-- Shows workspaces 1-5 permanently (plus 6-9 when occupied), renders real app PNG
-- icons for open windows, and highlights the focused workspace in Phosphor Green.

local colors = require("colors")
local settings = require("settings")

local home = os.getenv("HOME")
local icon_helper = home .. "/.config/sketchybar/helpers/app_icon"
local icon_cache = home .. "/.cache/sketchybar/app_icons"
local MAX_APP_ICONS = 3

sbar.add("event", "aerospace_workspace_change")

local WORKSPACE_LAYOUT = {
  { display = 1, workspaces = { "1", "2", "3", "4", "5", "6", "7", "8", "9" } },
}

local STYLE = {
  bracket_bg       = colors.deep_sea,
  bracket_border   = colors.benthic,
  bracket_height   = 26,
  active_bg        = colors.void,
  active_border    = colors.benthic,
  active_text      = colors.green,
  occupied_text    = colors.specter,
  empty_text       = colors.hadal,
}

local workspace_items = {}
local padding_items = {}
local workspace_to_display = {}

for _, group in ipairs(WORKSPACE_LAYOUT) do
  for _, ws in ipairs(group.workspaces) do
    workspace_to_display[ws] = group.display
  end
end

local function create_workspace_item(ws)
  local display = workspace_to_display[ws] or "active"

  local item = sbar.add("item", "aws." .. ws, {
    position = "left",
    display = display,
    icon = {
      font = {
        family = settings.font.text,
        style = settings.font.style_map["Bold"],
        size = 12.5,
      },
      string = ws,
      padding_left = 6,
      padding_right = 6,
      color = STYLE.empty_text,
    },
    label = { drawing = false },
    padding_left = 2,
    padding_right = 1,
    background = {
      drawing = false,
      color = STYLE.active_bg,
      border_color = STYLE.active_border,
      border_width = 1,
      corner_radius = 4,
      height = 20,
    },
    click_script = "aerospace workspace " .. ws,
    drawing = "off",
  })

  local slots = {}
  for j = 1, MAX_APP_ICONS do
    slots[j] = sbar.add("item", string.format("aws.icon.%s.%d", ws, j), {
      position = "left",
      display = display,
      width = 19,
      padding_left = 1,
      padding_right = 1,
      icon = { drawing = false },
      label = { drawing = false },
      background = {
        drawing = true,
        color = colors.transparent,
        border_width = 0,
        corner_radius = 4,
        image = {
          drawing = true,
          scale = 0.135,
        },
      },
      click_script = "aerospace workspace " .. ws,
      drawing = "off",
    })
  end

  item:subscribe("mouse.clicked", function(env)
    if env.BUTTON == "right" then
      sbar.exec("aerospace move-node-to-workspace " .. ws)
    end
  end)

  return item, slots
end

local function create_padding_item(ws, display)
  return sbar.add("item", "aws.pad." .. ws, {
    position = "left",
    display = display,
    width = 2,
    drawing = "off",
  })
end

local function ensure_workspace_exists(ws)
  if workspace_items[ws] then
    return workspace_items[ws]
  end

  local display = workspace_to_display[ws] or "active"
  local item, slots = create_workspace_item(ws)
  local pad = create_padding_item(ws, display)

  workspace_items[ws] = { item = item, slots = slots, display = display }
  padding_items[ws] = pad.name

  return workspace_items[ws]
end

local function set_workspace_visibility(ws, visible)
  local workspace = ensure_workspace_exists(ws)
  local drawing_state = visible and "on" or "off"

  workspace.item:set({ drawing = drawing_state })
  sbar.set(padding_items[ws], { drawing = drawing_state })
  if not visible then
    for _, slot in ipairs(workspace.slots or {}) do
      slot:set({ drawing = "off" })
    end
  end
end

local function shell_quote(value)
  return "'" .. value:gsub("'", "'\\''") .. "'"
end

local function icon_cache_path(app_name)
  local safe = app_name:gsub("[^%w%.%-_]", "_")
  return icon_cache .. "/" .. safe .. ".png"
end

local function set_slot_icon(slot, app_name)
  local path = icon_cache_path(app_name)
  local cached = io.open(path, "rb")
  if cached then
    cached:close()
    slot:set({ drawing = "on", background = { image = path } })
    return
  end

  local cmd = string.format("%s %s %s 128", shell_quote(icon_helper), shell_quote(app_name), shell_quote(path))
  sbar.exec(cmd, function()
    local generated = io.open(path, "rb")
    if generated then
      generated:close()
      slot:set({ drawing = "on", background = { image = path } })
    else
      slot:set({ drawing = "off" })
    end
  end)
end

local function update_all_workspaces()
  sbar.exec(
    'aerospace list-windows --all --format "%{workspace}|%{app-name}" && echo "---" && aerospace list-workspaces --focused',
    function(output)
      local parts = {}
      for s in output:gmatch("[^---]+") do
        table.insert(parts, s)
      end

      local window_data = parts[1] or ""
      local focused_workspace = (parts[2] or ""):gsub("%s+", "")

      local workspace_apps = {}
      for _, group in ipairs(WORKSPACE_LAYOUT) do
        for _, ws in ipairs(group.workspaces) do
          workspace_apps[ws] = {}
        end
      end

      for line in window_data:gmatch("[^\r\n]+") do
        local ws, app = line:match("([^|]+)|([^|]+)")
        if ws and app and workspace_apps[ws] then
          table.insert(workspace_apps[ws], app)
        end
      end

      for ws, apps in pairs(workspace_apps) do
        local workspace = ensure_workspace_exists(ws)
        local has_windows = #apps > 0
        local always_show = (ws == "1" or ws == "2" or ws == "3" or ws == "4" or ws == "5")
        local should_show = (ws == focused_workspace) or has_windows or always_show
        local is_focused = (ws == focused_workspace)

        set_workspace_visibility(ws, should_show)

        if should_show then
          local seen_apps = {}
          local shown = 0
          for _, app_name in ipairs(apps) do
            if not seen_apps[app_name] and shown < MAX_APP_ICONS then
              seen_apps[app_name] = true
              shown = shown + 1
              set_slot_icon(workspace.slots[shown], app_name)
            end
          end

          for slot_index = shown + 1, MAX_APP_ICONS do
            workspace.slots[slot_index]:set({ drawing = "off" })
          end

          local text_color = STYLE.empty_text
          if is_focused then
            text_color = STYLE.active_text
          elseif has_windows then
            text_color = STYLE.occupied_text
          end

          workspace.item:set({
            icon = { color = text_color },
            background = {
              drawing = is_focused,
              color = STYLE.active_bg,
              border_color = STYLE.active_border,
              border_width = 1,
            },
          })
        end
      end
    end
  )
end

-- Create all workspace items and wrap in a crisp Abyssal Dock bracket
for _, group in ipairs(WORKSPACE_LAYOUT) do
  local display = group.display
  local item_names = {}
  for _, ws in ipairs(group.workspaces) do
    local workspace = ensure_workspace_exists(ws)
    table.insert(item_names, workspace.item.name)
    for _, slot in ipairs(workspace.slots or {}) do
      table.insert(item_names, slot.name)
    end
  end

  sbar.add("bracket", "aws.bracket." .. display, item_names, {
    display = display,
    background = {
      color = STYLE.bracket_bg,
      border_color = STYLE.bracket_border,
      height = STYLE.bracket_height,
      border_width = 1,
      corner_radius = 6,
    },
  })
end

sbar.add("item", "aws.trailing.padding", {
  position = "left",
  width = settings.group_paddings,
})

sbar.add("item", "aws.observer", { drawing = "off", updates = true })
  :subscribe({ "aerospace_workspace_change", "window_focus", "front_app_switched", "space_change" }, function(_)
    update_all_workspaces()
  end)

update_all_workspaces()
