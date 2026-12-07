-- ~/.config/sketchybar/items/aerospace_workspaces.lua
--
-- AeroSpace Workspace Integration for SketchyBar
-- Creates workspace indicators that show on their respective monitors,
-- display app icons for windows in each workspace, and handle click interactions

local colors = require("colors")
local settings = require("settings")

-- Real app icons (extracted from running apps, cached as PNGs)
local home = os.getenv("HOME")
local icon_helper = home .. "/.config/sketchybar/helpers/app_icon"
local icon_cache = home .. "/.cache/sketchybar/app_icons"
local MAX_APP_ICONS = 3

-- Register the custom event that AeroSpace will emit
sbar.add("event", "aerospace_workspace_change")

local minimal = os.getenv("SKETCHYBAR_MINIMAL") == "1"

-- ============================================================================
-- CONFIGURATION
-- ============================================================================

-- Workspace layout configuration
-- Display mapping: 3 = left monitor, 1 = middle monitor, 2 = right monitor
-- Each workspace will only appear on its designated monitor's bar
local WORKSPACE_LAYOUT = {
	{ display = 1, workspaces = { "1", "2", "3", "4", "5", "6", "7", "8", "9" } },
}

-- Visual styling constants
local STYLE = {
	chip_bg = colors.bg1, -- Background color for workspace chips
	chip_border = colors.black, -- Border color for workspace chips
	chip_height = 26, -- Height of workspace chips
	bracket_border = colors.bg2, -- Border color for workspace brackets
	active_icon_highlight = 0xfff265b5, -- Highlight color for active workspace icon
	active_label_highlight = colors.white, -- Highlight color for active workspace label
	inactive_icon_color = colors.white, -- Color for inactive workspace icons
	inactive_label_color = colors.grey, -- Color for inactive workspace labels
}

-- ============================================================================
-- STATE MANAGEMENT
-- ============================================================================

-- Storage for workspace items and their associated elements
local workspace_items = {} -- workspace -> { item, display }
local padding_items = {} -- workspace -> padding item name
local separator_items = {} -- display -> separator item name
local display_brackets = {} -- display -> bracket item

-- Build workspace -> display mapping for fast lookups
-- This allows us to quickly determine which monitor a workspace belongs to
local workspace_to_display = {}
for _, group in ipairs(WORKSPACE_LAYOUT) do
	for _, ws in ipairs(group.workspaces) do
		workspace_to_display[ws] = group.display
	end
end

-- ============================================================================
-- ITEM CREATION FUNCTIONS
-- ============================================================================

-- Creates a workspace item (the clickable chip that shows the workspace)
local function create_workspace_item(ws)
	local display = workspace_to_display[ws] or "active"

	local item = sbar.add("item", "aws." .. ws, {
		position = "left",
		display = display, -- Pin this chip to its designated monitor
		icon = {
			font = {
				family = "SF Pro",
				style = "Bold",
				size = 13.5,
			},
			string = ws, -- Display the workspace name/letter
			padding_left = 6,
			padding_right = 6,
			color = STYLE.inactive_icon_color,
			highlight_color = STYLE.active_icon_highlight,
		},
		label = { drawing = false },
		padding_right = 1,
		padding_left = 1,
		background = {
			drawing = "off",
		},
		click_script = "aerospace workspace " .. ws, -- Left click switches to workspace
		drawing = "off", -- Initially hidden
	})

	-- Real app-icon slots, placed directly after the workspace number.
	local slots = {}
	for j = 1, MAX_APP_ICONS do
		slots[j] = sbar.add("item", string.format("aws.icon.%s.%d", ws, j), {
			position = "left",
			display = display,
			width = 20,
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
					scale = 0.14,
				},
			},
			drawing = "off", -- Initially hidden
		})
	end

	-- Handle right-click to move focused window to this workspace
	item:subscribe("mouse.clicked", function(env)
		if env.BUTTON == "right" then
			sbar.exec("aerospace move-node-to-workspace " .. ws)
		end
	end)

	return item, slots
end

-- Creates a padding item for spacing between workspace groups
local function create_padding_item(ws, display)
	return sbar.add("item", "aws.pad." .. ws, {
		position = "left",
		display = display,
		width = settings.group_paddings,
		drawing = "off", -- Initially hidden
	})
end

-- Ensures a workspace item exists, creating it if necessary
local function ensure_workspace_exists(ws)
	if workspace_items[ws] then
		return workspace_items[ws]
	end

	local display = workspace_to_display[ws] or "active"
	local item, slots = create_workspace_item(ws)
	local pad = create_padding_item(ws, display)

	-- Store references to all created items
	workspace_items[ws] = { item = item, slots = slots, display = display }
	padding_items[ws] = pad.name

	return workspace_items[ws]
end

-- Creates separator items between monitor groups
local function create_separators()
	for _, group in ipairs(WORKSPACE_LAYOUT) do
		local display = group.display
		if not separator_items[display] then
			local sep = sbar.add("item", string.format("aws.sep.%d", display), {
				position = "left",
				display = display,
				width = settings.group_paddings * 2, -- Double width for visual separation
				drawing = "off", -- Initially hidden
			})
			separator_items[display] = sep.name
		end
	end
end

-- ============================================================================
-- VISIBILITY AND STYLING FUNCTIONS
-- ============================================================================

-- Shows or hides a workspace and its associated elements
local function set_workspace_visibility(ws, visible)
	local workspace = ensure_workspace_exists(ws)
	local drawing_state = visible and "on" or "off"

	-- Show/hide the main workspace item and padding
	workspace.item:set({ drawing = drawing_state })
	sbar.set(padding_items[ws], { drawing = drawing_state })
	if not visible then
		for _, slot in ipairs(workspace.slots or {}) do
			slot:set({ drawing = "off" })
		end
	end
end

-- ============================================================================
-- SEPARATOR MANAGEMENT
-- ============================================================================

-- Updates visibility of separators between workspace groups
local function update_separators()
	-- Check each pair of adjacent monitor groups
	for i = 1, (#WORKSPACE_LAYOUT - 1) do
		local left_workspaces = WORKSPACE_LAYOUT[i].workspaces
		local right_workspaces = WORKSPACE_LAYOUT[i + 1].workspaces

		local left_has_visible = false
		local right_has_visible = false

		-- Check if left group has any visible workspaces
		for _, ws in ipairs(left_workspaces) do
			if workspace_items[ws] and workspace_items[ws].item:query().geometry.drawing == "on" then
				left_has_visible = true
				break
			end
		end

		-- Check if right group has any visible workspaces
		for _, ws in ipairs(right_workspaces) do
			if workspace_items[ws] and workspace_items[ws].item:query().geometry.drawing == "on" then
				right_has_visible = true
				break
			end
		end

		-- Show separator only if both adjacent groups have visible workspaces
		local sep_name = separator_items[i]
		if sep_name then
			sbar.set(sep_name, {
				drawing = (left_has_visible and right_has_visible) and "on" or "off",
			})
		end
	end
end

-- ============================================================================
-- REAL APP ICON HELPERS
-- ============================================================================

local function shell_quote(value)
	return "'" .. value:gsub("'", "'\\''") .. "'"
end

local function icon_cache_path(app_name)
	local safe = app_name:gsub("[^%w%.%-_]", "_")
	return icon_cache .. "/" .. safe .. ".png"
end

-- Draws a cached icon, generating it on first use via the Swift helper.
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

-- ============================================================================
-- MAIN UPDATE LOGIC
-- ============================================================================

-- Main function that updates all workspace visibility and styling
local function update_all_workspaces()
	-- Use a very clear delimiter to separate the window list from the focused workspace
	sbar.exec(
		'aerospace list-windows --all --format "%{workspace}|%{app-name}" && echo "---" && aerospace list-workspaces --focused',
		function(output)
			-- Split the output by our custom delimiter
			local parts = {}
			for s in output:gmatch("[^---]+") do
				table.insert(parts, s)
			end

			local window_data = parts[1] or ""
			local focused_workspace = (parts[2] or ""):gsub("%s+", "")

			local workspace_apps = {}
			-- Pre-fill with empty tables for all defined workspaces
			for _, group in ipairs(WORKSPACE_LAYOUT) do
				for _, ws in ipairs(group.workspaces) do
					workspace_apps[ws] = {}
				end
			end

			-- Parse window data: "workspace|app-name"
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

					workspace.item:set({
						icon = { highlight = is_focused },
					})
				end
			end
			update_separators()
		end
	)
end

-- ============================================================================
-- INITIALIZATION
-- ============================================================================

-- Create all workspace items and register them for the bracket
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

	-- Create a single bracket for all items on this display
	display_brackets[display] = sbar.add("bracket", item_names, {
		display = display,
		background = {
			color = STYLE.chip_bg,
			border_color = STYLE.bracket_border,
			height = STYLE.chip_height + 2,
			border_width = 2,
		},
	})
end

-- Create separator items
create_separators()

-- Set up event observer for AeroSpace workspace changes
sbar.add("item", "aws.observer", { drawing = "off", updates = true })
	:subscribe({ "aerospace_workspace_change", "window_focus", "front_app_switched", "space_change" }, function(_)
		update_all_workspaces()
	end)

-- Perform initial update
update_all_workspaces()
