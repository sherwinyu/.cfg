-- Linear has tabs but no panes, so while it is frontmost the plain F18/F19
-- pane signals (D+U/I on the Apple keyboard, firmware keys on the ErgoDox)
-- become Linear's own previous/next tab: Cmd+Shift+[ / Cmd+Shift+].
-- Modified F18/F19 (Shift, Control) are left alone.
local M = {}

local LINEAR_BUNDLE_ID = "com.linear"
local hotkeys = {
	hs.hotkey.new({}, "f18", function()
		hs.eventtap.keyStroke({ "cmd", "shift" }, "[", 0)
	end),
	hs.hotkey.new({}, "f19", function()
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
