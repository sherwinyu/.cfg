-- Rex key bindings, migrated from tmux, WezTerm and iTerm2.
-- cmd+k keeps Rex's session picker.
-- Conflicts: ` uses WezTerm's pane_navigation key table (not tmux's prefix);
-- cmd+left, cmd+right, alt+left, alt+right and cmd+w keep Rex's defaults.

-- WezTerm: ~/.config/wezterm/wezterm.lua
rex.bind("f18", "pane.focus_previous")                                  -- :116 (callback; by request)
rex.bind("f19", "pane.focus_next")                                      -- :143 (callback; by request)
rex.bind("shift+f18", "client.tab.previous")                            -- :171 ActivateTabRelative(-1)
rex.bind("shift+f19", "client.tab.next")                                -- :176 ActivateTabRelative(1)
rex.bind("ctrl+shift+f18", "client.tab.move", { direction = "backward" }) -- :182 MoveTabRelative(-1)
rex.bind("ctrl+shift+f19", "client.tab.move", { direction = "forward" })  -- :188 MoveTabRelative(1)

-- WezTerm key table pane_navigation, entered with ` (:255, one-shot)
rex.bind("`", "client.mode.enter", { name = "pane_navigation", once = true })
rex.bind("pane_navigation/h", "pane.focus", { direction = "left" })    -- :267
rex.bind("pane_navigation/j", "pane.focus", { direction = "down" })    -- :271
rex.bind("pane_navigation/k", "pane.focus", { direction = "up" })      -- :275
rex.bind("pane_navigation/l", "pane.focus", { direction = "right" })   -- :279
rex.bind("pane_navigation/`", "pane.send_key", { key = "`" })          -- :284
rex.bind("pane_navigation/esc", "client.mode.exit")                    -- :440 PopKeyTable

-- iTerm2: GlobalKeyMap
rex.bind("alt+cmd+]", "client.tab.move", { direction = "forward" })    -- 0x5d-0x180000, action 34
rex.bind("alt+cmd+[", "client.tab.move", { direction = "backward" })   -- 0x5b-0x180000, action 33
rex.bind("shift+cmd+]", "pane.focus_next")                             -- 0x7d-0x120000, action 30
rex.bind("shift+cmd+[", "pane.focus_previous")                         -- 0x7b-0x120000, action 31
rex.bind("shift+left", "pane.focus", { direction = "left" })           -- 0xf702-0x220000, action 18
rex.bind("shift+right", "pane.focus", { direction = "right" })         -- 0xf703-0x220000, action 19
rex.bind("shift+up", "pane.focus", { direction = "up" })               -- 0xf700-0x220000, action 20
rex.bind("shift+down", "pane.focus", { direction = "down" })           -- 0xf701-0x220000, action 21
rex.bind("alt+shift+left", "pane.move", { direction = "left" })        -- 0xf702-0x2a0000, action 53
rex.bind("alt+shift+right", "pane.move", { direction = "right" })      -- 0xf703-0x2a0000, action 54
rex.bind("alt+shift+up", "pane.move", { direction = "up" })            -- 0xf700-0x2a0000, action 55
rex.bind("alt+shift+down", "pane.move", { direction = "down" })        -- 0xf701-0x2a0000, action 56
rex.bind("shift+enter", "pane.send_key", { key = "ctrl+j" })           -- 0xd-0x20000, action 12 "\n"

-- iTerm2: profile SherwinDefault Keyboard Map
rex.bind("ctrl+2", "pane.send_key", { key = "ctrl+space" })            -- 0x32-0x40000, hex 0x00
rex.bind("ctrl+3", "pane.send_key", { key = "esc" })                   -- 0x33-0x40000, hex 0x1b
rex.bind("ctrl+4", "pane.send_key", { key = "ctrl+\\" })               -- 0x34-0x40000, hex 0x1c
rex.bind("ctrl+5", "pane.send_key", { key = "ctrl+]" })                -- 0x35-0x40000, hex 0x1d
rex.bind("ctrl+6", "pane.send_key", { key = "ctrl+shift+6" })          -- 0x36-0x40000, hex 0x1e
rex.bind("ctrl+7", "pane.send_key", { key = "ctrl+shift+-" })          -- 0x37-0x40000, hex 0x1f
rex.bind("ctrl+8", "pane.send_key", { key = "backspace" })             -- 0x38-0x40000, hex 0x7f
rex.bind("ctrl+-", "pane.send_key", { key = "ctrl+shift+-" })          -- 0x2d-0x40000, hex 0x1f
rex.bind("delete", "pane.send_key", { key = "ctrl+d" })                -- 0xf728-0x0, hex 0x4
