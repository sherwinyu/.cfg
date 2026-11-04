require("hs.ipc")
hs.timer.doAfter(1000, function()
	hs.alert.show("Config loaded..")
end)
local handleUnblockHotkey = require("hosts-manager")
local hyper = { "cmd", "alt", "ctrl", "shift" }
local zoot = { "cmd", "alt", "ctrl" }
hs.hotkey.bind(hyper, "u", handleUnblockHotkey)
hs.hotkey.bind(hyper, "r", function()
	hs.alert.show("Config reloading....")
	-- hs.reload()
	hs.timer.doAfter(0.5, function()
		hs.reload()
	end)
end)


local fuzzyFinder = require("fuzzy-finder")
hs.hotkey.bind(zoot, "space", function()
	fuzzyFinder.show()
end)

hs.hotkey.bind(zoot, "y", function()
	ToggleApp("WhatsApp")
end)

local audio = require("audio-test")
audio.setupAudioHotkeys()
print("printing......... ===HELLO", audio.listAudioDevices())

-- Config other Spoons
hs.loadSpoon("MouseFollowsFocus"):start()

local hotkeyWatcher = require("hotkeys")
hotkeyWatcher:start()

-- In Linear, F18/F19 (pane prev/next elsewhere) switch tabs via Cmd+Shift+[ / ].
LinearKeys = require("linear-keys").start()

-- Window navigation (center-point based)
local windowNav = require("window-nav")
windowNav.bindHotkeys(zoot)

-- Button 4 is a held mouse layer: left = Back, right = Forward, both = Enter.
-- Mouse 8 types the latest saved Wispr Flow transcript.
require("mouse-layer"):start(require("wispr-transcript").typeLatest)

-- Popover for Linear issues and GitHub PRs: select one in WezTerm, or press
-- Hyper+I over one in any app. See README.
require("hover-peek"):start()
