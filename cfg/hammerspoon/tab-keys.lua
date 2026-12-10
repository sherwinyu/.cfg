-- In apps that don't take F18/F19 for tabs, the Shift+F18/F19 previous/next
-- tab signals (D+Y/O on the Apple keyboard, the same keys on the ErgoDox)
-- become that app's own tab shortcuts. Plain and Control F18/F19 pass through
-- untouched, and in every other app the hotkeys are disabled so the signals
-- reach the app (WezTerm, Rex, Cursor and Arc handle them natively).
local M = {}

-- Bundle ID -> { previous = keystroke, next = keystroke }, each { mods, key }.
local APPS = {
	["com.linear"] = {
		previous = { { "cmd", "shift" }, "[" },
		next = { { "cmd", "shift" }, "]" },
	},
	["notion.id"] = {
		previous = { { "ctrl", "shift" }, "tab" },
		next = { { "ctrl" }, "tab" },
	},
}

local current = nil

local function send(direction)
	local keys = current and APPS[current][direction]
	if keys then
		hs.eventtap.keyStroke(keys[1], keys[2], 0)
	end
end

local hotkeys = {
	hs.hotkey.new({ "shift" }, "f18", function()
		send("previous")
	end),
	hs.hotkey.new({ "shift" }, "f19", function()
		send("next")
	end),
}

local function update(app)
	local bundleID = app and app:bundleID()
	current = APPS[bundleID] and bundleID or nil
	for _, hotkey in ipairs(hotkeys) do
		if current then
			hotkey:enable()
		else
			hotkey:disable()
		end
	end
end

M.watcher = hs.application.watcher.new(function(_, eventType, app)
	if eventType == hs.application.watcher.activated then
		update(app)
	elseif eventType == hs.application.watcher.deactivated and app and app:bundleID() == current then
		update(nil)
	end
end)

function M.start()
	update(hs.application.frontmostApplication())
	M.watcher:start()
	return M
end

return M
