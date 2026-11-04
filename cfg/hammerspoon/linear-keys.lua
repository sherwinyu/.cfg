-- While Linear is frontmost, the Shift+F18/F19 previous/next tab signals
-- (D+Y/O on the Apple keyboard, the same keys on the ErgoDox) become Linear's
-- own tab shortcuts: Cmd+Shift+[ / Cmd+Shift+]. Plain and Control F18/F19
-- pass through untouched.
local M = {}

local LINEAR_BUNDLE_ID = "com.linear"
local hotkeys = {
	hs.hotkey.new({ "shift" }, "f18", function()
		hs.eventtap.keyStroke({ "cmd", "shift" }, "[", 0)
	end),
	hs.hotkey.new({ "shift" }, "f19", function()
		hs.eventtap.keyStroke({ "cmd", "shift" }, "]", 0)
	end),
}

local function setEnabled(enabled)
	for _, hotkey in ipairs(hotkeys) do
		if enabled then
			hotkey:enable()
		else
			hotkey:disable()
		end
	end
end

local function isLinear(app)
	return app ~= nil and app:bundleID() == LINEAR_BUNDLE_ID
end

M.watcher = hs.application.watcher.new(function(_, eventType, app)
	if eventType == hs.application.watcher.activated then
		setEnabled(isLinear(app))
	elseif eventType == hs.application.watcher.deactivated and isLinear(app) then
		setEnabled(false)
	end
end)

function M.start()
	setEnabled(isLinear(hs.application.frontmostApplication()))
	M.watcher:start()
	return M
end

return M
