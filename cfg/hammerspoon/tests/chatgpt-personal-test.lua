-- Run from ~/cfg: luajit hammerspoon/tests/chatgpt-personal-test.lua
local appPath = '/Applications/ChatGPT.app'
local executable = appPath .. '/Contents/MacOS/ChatGPT'
local home = os.getenv('HOME')
local personalData = home .. '/Library/Application Support/Codex'
local workData = home .. '/Library/Application Support/ChatGPT Profiles/Work/app'
local apps, commands, focused, launched, alerted
local function app(pid, path)
    return { pid = function() return pid end, path = function() return path or appPath end }
end
local work, personal = app(100), app(200)
local function setup()
    apps, commands, focused, launched, alerted = {}, {}, nil, nil, nil
    hs = {
        application = { applicationsForBundleID = function() return apps end },
        execute = function(command)
            local pid = tonumber(command:match('-p (%d+)'))
            return commands[pid], commands[pid] ~= nil
        end,
        alert = { show = function(message) alerted = message end },
        task = { new = function(path, callback, args)
            assert(path == '/usr/bin/open')
            return { start = function(self) launched = args; return self end }
        end },
    }
    return dofile('hammerspoon/chatgpt-personal.lua')
end
local function toggle(m) m.toggle(function(a) focused = a end) end
local m = setup()
apps = { work, personal }
commands[100] = executable .. ' --user-data-dir=' .. workData .. '\n'
commands[200] = executable .. '\n'
toggle(m)
assert(focused == personal and not launched, 'Work-first order must select legacy personal')
commands[200] = executable .. ' --user-data-dir=' .. personalData .. '\n'
focused = nil
toggle(m)
assert(focused == personal, 'Explicit personal profile must be selected')

m = setup()
apps = { work }
commands[100] = executable .. ' --user-data-dir=' .. workData .. '\n'
toggle(m)
assert(not focused and launched and not alerted, 'Work alone must launch personal')
assert(launched[1] == '-n')
assert(launched[3] == 'CODEX_HOME=' .. home .. '/.codex')
assert(launched[5] == 'CODEX_ELECTRON_USER_DATA_PATH=' .. personalData)
assert(launched[8] == '--user-data-dir=' .. personalData)

m = setup()
apps = { personal }
toggle(m)
assert(alerted and not launched and not focused, 'Failed inspection must stop')

m = setup()
apps = { personal }
commands[200] = executable .. ' --unexpected-argument'
toggle(m)
assert(alerted and not launched and not focused, 'Unknown arguments must stop')

m = setup()
apps = { app(300, '/Applications/ChatGPT.app/Contents/Frameworks/Helper.app') }
toggle(m)
assert(launched and not focused, 'Helpers must not become the personal target')
print('PASS: personal selection, work-only launch, inspection failure, unknown args, helpers')
