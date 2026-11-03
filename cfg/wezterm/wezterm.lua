local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- A GUI launched by Claude can inherit its child-session markers. Do not
-- propagate them to independent panes: Claude otherwise disables transcript
-- persistence and the Left-arrow shortcut to agent view (WEZ-06).
config.set_environment_variables = {
	CLAUDE_CODE_CHILD_SESSION = "",
	CLAUDECODE = "",
}

-- Font configuration
config.font = wezterm.font("JetBrains Mono", { weight = "Regular" })
config.font_size = 13.0

-- Color scheme (will be overridden by workspace-specific themes)
config.color_scheme = "Catppuccin Mocha"

-- Custom cursor colors
config.colors = {
	cursor_bg = "#ff1493", -- bright pink (DeepPink)
	cursor_border = "#ff1493",
}

-- Workspace-specific color schemes
local workspace_color_schemes = {
	cfg = {
		dark = "Catppuccin Mocha",
		light = "Tokyo Night Day",
	},
	oryoki = {
		dark = "Catppuccin Mocha",
		light = "Catppuccin Latte",
	},
	gamma = {
		dark = "Nord (Gogh)",
		light = "Solarized Light (Gogh)",
	},
}

-- Tab bar
config.hide_tab_bar_if_only_one_tab = false -- Show tab bar to display workspace
config.tab_bar_at_bottom = false
config.use_fancy_tab_bar = true
config.tab_max_width = 60
config.show_tabs_in_tab_bar = true
config.show_new_tab_button_in_tab_bar = false

-- Window configuration
config.window_decorations = "RESIZE"
config.window_background_opacity = 0.95
config.macos_window_background_blur = 20
config.window_close_confirmation = "NeverPrompt"

-- Initial window size
config.initial_cols = 120
config.initial_rows = 30

-- Scrollback
config.scrollback_lines = 10000

-- Helper to extract last directory from path
local function get_dir_name(cwd_uri)
	if not cwd_uri then
		return nil
	end
	local cwd = cwd_uri.file_path or tostring(cwd_uri)
	-- Remove trailing slash and get last two components
	cwd = cwd:gsub("/$", "")
	return cwd:match("([^/]+/[^/]+)$") or cwd:match("([^/]+)$") or cwd
end

-- Key bindings
config.keys = {
	-- Split panes
	{
		key = "d",
		mods = "CMD",
		action = wezterm.action.SplitHorizontal({ domain = "CurrentPaneDomain" }),
	},
	{
		key = "D",
		mods = "CMD|SHIFT",
		action = wezterm.action.SplitVertical({ domain = "CurrentPaneDomain" }),
	},
	-- Close pane
	{
		key = "w",
		mods = "CMD",
		action = wezterm.action.CloseCurrentPane({ confirm = false }),
	},
	-- Line navigation
	{
		key = "LeftArrow",
		mods = "CMD",
		action = wezterm.action.SendKey({ key = "a", mods = "CTRL" }),
	},
	{
		key = "RightArrow",
		mods = "CMD",
		action = wezterm.action.SendKey({ key = "e", mods = "CTRL" }),
	},
	-- Word navigation
	{
		key = "LeftArrow",
		mods = "OPT",
		action = wezterm.action.SendKey({ key = "b", mods = "ALT" }),
	},
	{
		key = "RightArrow",
		mods = "OPT",
		action = wezterm.action.SendKey({ key = "f", mods = "ALT" }),
	},
	-- Pane navigation (preserves zoom state)
	{
		key = "F18",
		mods = "NONE",
		action = wezterm.action_callback(function(window, pane)
			local tab = window:active_tab()
			local panes = tab:panes_with_info()
			if #panes <= 1 then return end

			-- Check if currently zoomed
			local is_zoomed = false
			for _, pane_info in ipairs(panes) do
				if pane_info.is_zoomed then
					is_zoomed = true
					break
				end
			end

			-- Unzoom, navigate, then re-zoom
			if is_zoomed then
				window:perform_action(wezterm.action.SetPaneZoomState(false), pane)
			end
			window:perform_action(wezterm.action.ActivatePaneDirection("Prev"), pane)
			if is_zoomed then
				window:perform_action(wezterm.action.SetPaneZoomState(true), pane)
			end
		end),
	},
	{
		key = "F19",
		mods = "NONE",
		action = wezterm.action_callback(function(window, pane)
			local tab = window:active_tab()
			local panes = tab:panes_with_info()
			if #panes <= 1 then return end

			-- Check if currently zoomed
			local is_zoomed = false
			for _, pane_info in ipairs(panes) do
				if pane_info.is_zoomed then
					is_zoomed = true
					break
				end
			end

			-- Unzoom, navigate, then re-zoom
			if is_zoomed then
				window:perform_action(wezterm.action.SetPaneZoomState(false), pane)
			end
			window:perform_action(wezterm.action.ActivatePaneDirection("Next"), pane)
			if is_zoomed then
				window:perform_action(wezterm.action.SetPaneZoomState(true), pane)
			end
		end),
	},
	-- Tab navigation
	{
		key = "F18",
		mods = "SHIFT",
		action = wezterm.action.ActivateTabRelative(-1),
	},
	{
		key = "F19",
		mods = "SHIFT",
		action = wezterm.action.ActivateTabRelative(1),
	},
	-- Move tabs left/right
	{
		key = "F18",
		mods = "CTRL|SHIFT",
		action = wezterm.action.MoveTabRelative(-1),
	},
	{
		key = "F19",
		mods = "CTRL|SHIFT",
		action = wezterm.action.MoveTabRelative(1),
	},
	-- Rotate panes (move pane position within tab)
	{
		key = "F18",
		mods = "CTRL",
		action = wezterm.action.RotatePanes("CounterClockwise"),
	},
	{
		key = "F19",
		mods = "CTRL",
		action = wezterm.action.RotatePanes("Clockwise"),
	},
	-- Pane zoom toggle
	{
		key = "Enter",
		mods = "CMD|SHIFT",
		action = wezterm.action.TogglePaneZoomState,
	},
	-- Launcher and navigator
	{
		key = "k",
		mods = "CMD",
		action = wezterm.action.ShowLauncher,
	},
	{
		key = "k",
		mods = "CMD|SHIFT",
		action = wezterm.action.ShowTabNavigator,
	},
	-- Switch to last used tab
	{
		key = "Tab",
		mods = "CTRL",
		action = wezterm.action.ActivateLastTab,
	},
	-- Quick select and pane select
	{
		key = "s",
		mods = "CMD",
		action = wezterm.action.QuickSelect,
	},
	{
		key = "p",
		mods = "CMD",
		action = wezterm.action.PaneSelect,
	},
	-- Copy mode and command palette
	{
		key = "s",
		mods = "CMD|SHIFT",
		action = wezterm.action.ActivateCopyMode,
	},
	{
		key = "p",
		mods = "CMD|SHIFT",
		action = wezterm.action.ActivateCommandPalette,
	},
	-- Disable Cmd+Q (prevent accidental quit)
	{
		key = "q",
		mods = "CMD",
		action = wezterm.action.DisableDefaultAssignment,
	},
	-- Leader key pane navigation (` + hjkl)
	{
		key = "`",
		action = wezterm.action.ActivateKeyTable({
			name = "pane_navigation",
			timeout_milliseconds = 1000,
		}),
	},
}

-- Key tables
config.key_tables = {
	pane_navigation = {
		{
			key = "h",
			action = wezterm.action.ActivatePaneDirection("Left"),
		},
		{
			key = "j",
			action = wezterm.action.ActivatePaneDirection("Down"),
		},
		{
			key = "k",
			action = wezterm.action.ActivatePaneDirection("Up"),
		},
		{
			key = "l",
			action = wezterm.action.ActivatePaneDirection("Right"),
		},
		-- Send literal backtick on double tap
		{
			key = "`",
			action = wezterm.action.SendKey({ key = "`" }),
		},
		-- Workspace navigation (prev/next)
		{
			key = "p",
			action = wezterm.action.SwitchWorkspaceRelative(-1),
		},
		{
			key = "n",
			action = wezterm.action.SwitchWorkspaceRelative(1),
		},
		-- Workspace switching with color scheme updates
		{
			key = "1",
			action = wezterm.action_callback(function(window, pane)
				window:perform_action(wezterm.action.SwitchToWorkspace({ name = "cfg" }), pane)
				wezterm.time.call_after(0.1, function()
					update_color_scheme_for_workspace(window)
				end)
			end),
		},
		{
			key = "2",
			action = wezterm.action_callback(function(window, pane)
				window:perform_action(wezterm.action.SwitchToWorkspace({ name = "oryoki" }), pane)
				wezterm.time.call_after(0.1, function()
					update_color_scheme_for_workspace(window)
				end)
			end),
		},
		{
			key = "3",
			action = wezterm.action_callback(function(window, pane)
				window:perform_action(wezterm.action.SwitchToWorkspace({ name = "gamma" }), pane)
				wezterm.time.call_after(0.1, function()
					update_color_scheme_for_workspace(window)
				end)
			end),
		},
		-- Toggle short/long pane badges in the tab bar (leader b)
		{
			key = "b",
			action = wezterm.action_callback(function(window, pane)
				wezterm.GLOBAL.badge_long = not wezterm.GLOBAL.badge_long
				-- Long badges need wider tabs
				for _, w in ipairs(wezterm.gui.gui_windows()) do
					local overrides = w:get_config_overrides() or {}
					overrides.tab_max_width = wezterm.GLOBAL.badge_long and 100 or nil
					w:set_config_overrides(overrides)
				end
			end),
		},
		-- Set this pane's manual badge (leader r); empty input clears it
		{
			key = "r",
			action = wezterm.action.PromptInputLine({
				description = "Badge for this pane (max 3 words, empty to clear):",
				action = wezterm.action_callback(function(window, pane, line)
					local tty = pane:get_tty_name()
					if line == nil or not tty then
						return
					end
					local args = line:match("%S") and { line } or { "-c" }
					wezterm.run_child_process({
						"env", "CLAUDE_WEZTERM_TTY=" .. tty,
						wezterm.home_dir .. "/cfg/wezterm/badge.sh", table.unpack(args),
					})
				end),
			}),
		},
		-- Show all pane labels (leader i)
		{
			key = "i",
			action = wezterm.action_callback(function(window, pane)
				local tab = window:active_tab()
				local panes = tab:panes()
				local alphabet = "asdfqwerzxcvjklmiuopghtybn"
				local lines = {}
				for idx, p in ipairs(panes) do
					local label = alphabet:sub(idx, idx)
					local title = p:get_title()
					local claude_prompt = p:get_user_vars().claude_prompt or ""
					local active = (p:pane_id() == pane:pane_id()) and " <-" or ""
					if claude_prompt ~= "" then
						table.insert(lines, string.format("[%s] %s: %s%s", label, title, claude_prompt, active))
					else
						table.insert(lines, string.format("[%s] %s%s", label, title, active))
					end
				end
				local msg = table.concat(lines, "\n")
				-- Strip non-ASCII to avoid utf-8 encoding issues
				msg = msg:gsub("[^\32-\126\n]", "")
				wezterm.run_child_process({
					"osascript", "-e",
					'display dialog "' .. msg:gsub('"', '\\"'):gsub("\n", "\\n") .. '" with title "Pane Labels" buttons {"OK"} default button "OK" giving up after 5',
				})
			end),
		},
		-- Rebalance panes evenly (leader =)
		{
			key = "=",
			action = wezterm.action_callback(function(window, pane)
				-- Get all panes in current tab
				local tab = window:active_tab()
				local panes = tab:panes()

				if #panes <= 1 then
					return
				end

				-- For simplicity, we'll resize all panes to try to make them more equal
				-- This is a workaround since WezTerm doesn't have built-in even balancing

				-- Get the tab size
				local tab_size = tab:get_size()
				local cols = tab_size.cols
				local rows = tab_size.rows

				-- Calculate target sizes (this is a simplified approach)
				-- In a real implementation, we'd need to analyze the split tree structure

				-- For now, let's try to resize panes by adjusting them towards average size
				local total_panes = #panes

				-- Balance with larger increments for faster results
				-- This approach sends resize commands to quickly even out the panes
				for i = 1, 3 do -- Fewer passes with larger adjustments
					for _, p in ipairs(panes) do
						local pane_size = p:get_dimensions()

						-- Calculate target sizes with more aggressive adjustments
						local avg_cols = math.floor(cols / total_panes)
						local avg_rows = math.floor(rows / total_panes)

						-- Use increments of 10 for faster rebalancing
						if pane_size.cols > avg_cols + 10 then
							window:perform_action(wezterm.action.AdjustPaneSize({ "Left", 10 }), p)
						elseif pane_size.cols < avg_cols - 10 then
							window:perform_action(wezterm.action.AdjustPaneSize({ "Right", 10 }), p)
						end

						if pane_size.rows > avg_rows + 5 then
							window:perform_action(wezterm.action.AdjustPaneSize({ "Up", 10 }), p)
						elseif pane_size.rows < avg_rows - 5 then
							window:perform_action(wezterm.action.AdjustPaneSize({ "Down", 10 }), p)
						end
					end
				end

				-- Show notification that rebalancing was attempted
				claude_notify("Panes", "Attempted to rebalance " .. total_panes .. " panes")
			end),
		},
		-- Exit the key table
		{
			key = "Escape",
			action = "PopKeyTable",
		},
	},
}

-- Mouse bindings
config.mouse_bindings = {
	-- Right click to paste
	{
		event = { Down = { streak = 1, button = "Right" } },
		mods = "NONE",
		action = wezterm.action.PasteFrom("Clipboard"),
	},
}

-- Performance
config.max_fps = 60
config.animation_fps = 1

-- Bell configuration
config.audible_bell = "SystemBeep"  -- Enable audible system beep
config.visual_bell = {
	fade_in_function = "EaseIn",
	fade_in_duration_ms = 150,
	fade_out_function = "EaseOut",
	fade_out_duration_ms = 150,
}

-- Custom bell handler for notifications (in addition to audible bell)
wezterm.on("bell", function(window, pane)
	wezterm.gui.gui_windows()[1]:toast_notification(
		"WezTerm Alert",
		"Terminal bell triggered in " .. (pane:get_title() or "pane"),
		nil,
		4000
	)
end)

-- Cursor configuration
config.default_cursor_style = "BlinkingBlock"
config.cursor_blink_rate = 800
config.cursor_thickness = "200%"

-- Claude Code integration helpers
function claude_notify(title, message)
	wezterm.gui.gui_windows()[1]:toast_notification("Claude Code - " .. title, message, nil, 4000)
end

function claude_permission_request(permission)
	claude_notify("Permission Required", "Claude Code needs permission: " .. permission)
end

function claude_task_complete(task)
	claude_notify("Task Complete", task)
end

-- Pane naming helpers
function set_pane_title(title)
	-- Function to help with setting pane titles from Lua
	-- This would be called from the shell using wezterm cli
	return wezterm.action_callback(function(window, pane)
		-- This sets the pane title, which will show in the tab title when active
		pane:send_text(string.format("\027]2;%s\027\\", title))
	end)
end

-- System theme detection and workspace color scheme switching
local function get_system_appearance()
	local success, stdout = wezterm.run_child_process({ "defaults", "read", "-g", "AppleInterfaceStyle" })
	if success and stdout:match("Dark") then
		return "dark"
	else
		return "light"
	end
end

local function update_color_scheme_for_workspace(window)
	local workspace_name = window:active_workspace()
	local appearance = get_system_appearance()

	if workspace_color_schemes[workspace_name] then
		local color_scheme = workspace_color_schemes[workspace_name][appearance]
		if color_scheme then
			local overrides = window:get_config_overrides() or {}
			overrides.color_scheme = color_scheme
			window:set_config_overrides(overrides)
		end
	end
end

-- Update color scheme when workspace changes
wezterm.on("window-config-reloaded", function(window, pane)
	update_color_scheme_for_workspace(window)
end)

-- Update color scheme when switching workspaces
wezterm.on("mux-startup", function()
	-- Set up a timer to periodically check and update themes
	wezterm.time.call_after(1, function()
		for _, window in ipairs(wezterm.mux.all_windows()) do
			update_color_scheme_for_workspace(window:gui_window())
		end
	end)
end)

-- Export for shell scripts
wezterm.on("user-var-changed", function(window, pane, name, value)
	if name == "CLAUDE_NOTIFY_TITLE" and pane.user_vars.CLAUDE_NOTIFY_MESSAGE then
		claude_notify(value, pane.user_vars.CLAUDE_NOTIFY_MESSAGE)
	elseif name == "CLAUDE_NOTIFY_MESSAGE" and pane.user_vars.CLAUDE_NOTIFY_TITLE then
		claude_notify(pane.user_vars.CLAUDE_NOTIFY_TITLE, value)
	end
end)


-- Helper to get pane display name (title or directory)
local function get_pane_name(p)
	local title = p:get_title()
	if not title or title == "" or title:match("^%s*$") or title:match("zsh") or title:match("bash") then
		local dir = get_dir_name(p:get_current_working_dir())
		return dir or "pane"
	end
	return title
end

wezterm.on("update-right-status", function(window, pane)
	local cwd_uri = pane:get_current_working_dir()
	local cwd = get_dir_name(cwd_uri) or ""
	local workspace = window:active_workspace()

	local status_elements = {}

	local tab = window:active_tab()
	local panes = tab:panes_with_info()
	local pane_count = #panes

	local current_index = 0
	local is_zoomed = false

	for i, pane_info in ipairs(panes) do
		if pane_info.pane:pane_id() == pane:pane_id() then
			current_index = i
			is_zoomed = pane_info.is_zoomed
			break
		end
	end

	if pane_count > 1 and is_zoomed then
		local prev_index = current_index > 1 and current_index - 1 or pane_count
		local prev_name = get_pane_name(panes[prev_index].pane)

		local next_index = current_index < pane_count and current_index + 1 or 1
		local next_name = get_pane_name(panes[next_index].pane)

		table.insert(status_elements, { Foreground = { Color = "#f7768e" } })
		table.insert(status_elements, { Text = " ‹" .. prev_name .. " " })
		table.insert(status_elements, { Foreground = { Color = "#ff9e64" } })
		table.insert(status_elements, { Text = "| [" .. current_index .. "/" .. pane_count .. "] |" })
		table.insert(status_elements, { Foreground = { Color = "#f7768e" } })
		table.insert(status_elements, { Text = " " .. next_name .. "› " })
	end

	table.insert(status_elements, { Foreground = { Color = "#bb9af7" } })
	table.insert(status_elements, { Text = " " .. workspace .. " " })
	table.insert(status_elements, { Foreground = { Color = "#7aa2f7" } })
	table.insert(status_elements, { Text = "| 📁 " .. cwd .. " " })

	window:set_right_status(wezterm.format(status_elements))
end)

-- Pane badges, set with ~/cfg/wezterm/badge.sh via user vars:
-- badge (manual, short only) and agent_badge_{short,long} (agents).
-- Leader+b toggles which agent badge length the tab bar shows.
local BADGE_COLORS = { badge = "#e8590c", agent_badge = "#8839ef" }
local MIN_TITLE_WIDTH = 12

local function get_tab_badges(tab)
	-- Active pane first, then the rest of the tab's panes
	local vars_list = { tab.active_pane.user_vars }
	local mux_tab = wezterm.mux.get_tab(tab.tab_id)
	if mux_tab then
		for _, p in ipairs(mux_tab:panes()) do
			table.insert(vars_list, p:get_user_vars())
		end
	end

	local want, other = "agent_badge_short", "agent_badge_long"
	if wezterm.GLOBAL.badge_long then
		want, other = other, want
	end

	-- First non-empty value across the tab's panes, trying each var name in order
	local function first(...)
		for _, vars in ipairs(vars_list) do
			for _, name in ipairs({ ... }) do
				local text = vars[name]
				if text and text ~= "" then
					return text
				end
			end
		end
	end

	local badges = {}
	local manual = first("badge")
	if manual then
		table.insert(badges, { text = manual, color = BADGE_COLORS.badge })
	end
	local agent = first(want, other)
	if agent then
		table.insert(badges, { text = agent, color = BADGE_COLORS.agent_badge })
	end
	return badges
end

-- Custom tab bar to show workspace and directory
wezterm.on("format-tab-title", function(tab, tabs, panes, config, hover, max_width)
	local workspace = tab.active_pane.user_vars.WEZTERM_WORKSPACE or wezterm.mux.get_active_workspace()
	local pane = tab.active_pane
	local title = tab.tab_title

	if title and #title > 0 then
		title = title
	else
		-- Use directory name if available, otherwise pane title
		local dir_name = get_dir_name(pane.current_working_dir)
		title = dir_name or pane.title
	end

	-- Show workspace name in first tab
	if tab.tab_index == 0 and workspace then
		title = string.format("[%s] %s", workspace, title)
	end

	local tab_style = {}
	if tab.is_active then
		table.insert(tab_style, { Background = { Color = "#89b4fa" } })
		table.insert(tab_style, { Foreground = { Color = "#1e1e2e" } })
		table.insert(tab_style, { Attribute = { Intensity = "Bold" } })
	else
		-- Keep inactive tab labels readable against the color-scheme background.
		table.insert(tab_style, { Foreground = { Color = hover and "#ffffff" or "#cdd6f4" } })
	end

	-- Title first, then badges. Badges get whatever width the title leaves,
	-- but the title always keeps at least MIN_TITLE_WIDTH columns.
	local badges = get_tab_badges(tab)
	local badges_width = 0
	for _, b in ipairs(badges) do
		badges_width = badges_width + wezterm.column_width(b.text) + 3 -- padding + gap
	end
	title = wezterm.truncate_right(title, math.max(max_width - badges_width - 2, MIN_TITLE_WIDTH))
	local remaining = max_width - wezterm.column_width(title) - 2

	local tab_title_elements = {}
	for _, s in ipairs(tab_style) do
		table.insert(tab_title_elements, s)
	end
	table.insert(tab_title_elements, { Text = " " .. title .. " " })

	for _, b in ipairs(badges) do
		local text = wezterm.truncate_right(b.text, remaining - 3)
		if wezterm.column_width(text) == 0 then
			break
		end
		table.insert(tab_title_elements, "ResetAttributes")
		table.insert(tab_title_elements, { Background = { Color = b.color } })
		table.insert(tab_title_elements, { Foreground = { Color = "#ffffff" } })
		table.insert(tab_title_elements, { Attribute = { Intensity = "Bold" } })
		table.insert(tab_title_elements, { Text = " " .. text .. " " })
		table.insert(tab_title_elements, "ResetAttributes")
		table.insert(tab_title_elements, { Text = " " })
		remaining = remaining - wezterm.column_width(text) - 3
	end

	return tab_title_elements
end)

-- Window title with workspace and full directory path
wezterm.on("format-window-title", function(tab, pane, tabs, panes, config)
	local workspace = wezterm.mux.get_active_workspace()
	local cwd = ""
	if pane.current_working_dir then
		cwd = pane.current_working_dir.file_path or tostring(pane.current_working_dir)
	end
	return string.format("[%s] %s", workspace, cwd)
end)

-- Workspace creation functions
local function create_cfg_workspace()
	local mux = wezterm.mux

	-- Create main tab with splits
	local main_tab, main_pane, main_window = mux.spawn_window({
		workspace = "cfg",
		cwd = wezterm.home_dir .. "/cfg",
	})
	main_tab:set_title("Main")

	-- Split for config status
	local config_pane = main_pane:split({
		direction = "Right",
		size = 0.5,
	})
	config_pane:send_text(
		'alias config="git --git-dir=/Users/sherwin/.cfg/ --work-tree=/Users/sherwin"\nconfig status\n'
	)

	-- Split for claude sessions
	local claude_pane = config_pane:split({
		direction = "Bottom",
		size = 0.5,
	})
	claude_pane:send_text("claude session list\n")

	-- Create Wez tab
	local wez_tab, wez_pane = main_window:spawn_tab({
		cwd = wezterm.home_dir .. "/cfg/wezterm",
	})
	wez_tab:set_title("Wez")

	-- Create nvim config tab
	local nvim_tab, nvim_pane = main_window:spawn_tab({
		cwd = wezterm.home_dir .. "/cfg/nvim",
	})
	nvim_tab:set_title("nvimc")

	-- Create karabiner tab
	local karabiner_tab, karabiner_pane = main_window:spawn_tab({
		cwd = wezterm.home_dir .. "/cfg/karabiner-config",
	})
	karabiner_tab:set_title("karabiner")

	-- Create hammerspoon tab
	local hammer_tab, hammer_pane = main_window:spawn_tab({
		cwd = wezterm.home_dir .. "/cfg/hammerspoon",
	})
	hammer_tab:set_title("hammerspoon")

	-- Activate main tab
	main_tab:activate()
end

local function create_oryoki_workspace()
	local mux = wezterm.mux

	-- Create main tab
	local main_tab, main_pane, main_window = mux.spawn_window({
		workspace = "oryoki",
		cwd = wezterm.home_dir .. "/projects/oryoki",
	})
	main_tab:set_title("Main")

	-- Activate main tab
	main_tab:activate()
end

local function create_gamma_workspace()
	local mux = wezterm.mux

	-- Create main tab
	local main_tab, main_pane, main_window = mux.spawn_window({
		workspace = "gamma",
		cwd = wezterm.home_dir .. "/projects/gamma",
	})
	main_tab:set_title("Main")

	-- Setup direnv hook for main pane
	main_pane:send_text('eval "$(direnv hook zsh)"\n')

	-- Split for git status
	local git_pane = main_pane:split({
		direction = "Right",
		size = 0.5,
		cwd = wezterm.home_dir .. "/projects/gamma",
	})
	git_pane:send_text('eval "$(direnv hook zsh)"\ngit status\n')

	-- Split for additional commands
	local extra_pane = git_pane:split({
		direction = "Bottom",
		size = 0.5,
		cwd = wezterm.home_dir .. "/projects/gamma",
	})
	extra_pane:send_text('eval "$(direnv hook zsh)"\n')

	-- Create Dev tab with tall splits
	local dev_tab, dev_main_pane = main_window:spawn_tab({
		cwd = wezterm.home_dir .. "/projects/gamma",
	})
	dev_tab:set_title("Dev")

	-- Dev pane 1: git status
	dev_main_pane:send_text('eval "$(direnv hook zsh)"\ngs\n')

	-- Dev pane 2: client dev server (tall split)
	local client_pane = dev_main_pane:split({
		direction = "Right",
		size = 0.33,
		cwd = wezterm.home_dir .. "/projects/gamma",
	})
	client_pane:send_text('eval "$(direnv hook zsh)"\ncd packages/client; nvm use\nyarn dev:remote:turbo\n')

	-- Dev pane 3: server directory (tall split)
	local server_pane = client_pane:split({
		direction = "Right",
		size = 0.5,
		cwd = wezterm.home_dir .. "/projects/gamma",
	})
	server_pane:send_text('eval "$(direnv hook zsh);"\ncd packages/server; nvm use\n')

	-- Dev pane 4: hocuspocus server (tall split)
	local hocus_pane = server_pane:split({
		direction = "Right",
		size = 1.0,
		cwd = wezterm.home_dir .. "/projects/gamma",
	})
	hocus_pane:send_text('eval "$(direnv hook zsh)"\nyarn workspace hocuspocus dev\n')

	-- Activate main tab
	main_tab:activate()
end

-- GUI startup event
wezterm.on("gui-startup", function(cmd)
	-- Create all workspaces on startup
	create_cfg_workspace()
	create_oryoki_workspace()
	create_gamma_workspace()

	-- Set cfg as the active workspace
	local mux = wezterm.mux
	mux.set_active_workspace("cfg")
end)

return config
