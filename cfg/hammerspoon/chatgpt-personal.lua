-- Both ChatGPT accounts use the same signed app. Never select by bundle ID alone.
local M = {}
local appPath = "/Applications/ChatGPT.app"
local executable = appPath .. "/Contents/MacOS/ChatGPT"
local home = os.getenv("HOME")
local personalData = home .. "/Library/Application Support/Codex"
local workData = home .. "/Library/Application Support/ChatGPT Profiles/Work/app"
local launchTask

function M.findPersonal()
    local personal, uncertain
    for _, app in ipairs(hs.application.applicationsForBundleID("com.openai.codex")) do
        if app:path() == appPath then
            local command, ok = hs.execute("/bin/ps -ww -p " .. tostring(app:pid()) .. " -o command=")
            command = (command or ""):gsub("%s+$", "")
            if not ok or command == "" then
                uncertain = "Could not inspect a ChatGPT process."
            elseif command == executable
                or command == executable .. " --user-data-dir=" .. personalData then
                personal = app
            elseif command ~= executable .. " --user-data-dir=" .. workData then
                -- An unfamiliar launch format must not be mistaken for personal.
                uncertain = "Unrecognized ChatGPT launch arguments."
            end
        end
    end
    return personal, uncertain
end

function M.toggle(toggleRunningApp)
    local personal, err = M.findPersonal()
    if personal then
        toggleRunningApp(personal)
        return
    end
    if err then
        hs.alert.show("Personal ChatGPT: " .. err)
        return
    end
    if launchTask then return end
    -- A plain open/launchOrFocusByBundleID could focus Work. Specify both profile
    -- overrides and Chromium's early user-data-dir, just like the work launcher.
    launchTask = hs.task.new("/usr/bin/open", function(code, _, stderr)
        launchTask = nil
        if code ~= 0 then
            print("Personal ChatGPT launch failed:", stderr)
            hs.alert.show("Could not launch personal ChatGPT.")
        end
    end, {
        "-n",
        "--env", "CODEX_HOME=" .. home .. "/.codex",
        "--env", "CODEX_ELECTRON_USER_DATA_PATH=" .. personalData,
        appPath, "--args", "--user-data-dir=" .. personalData,
    })
    if not launchTask or not launchTask:start() then
        launchTask = nil
        hs.alert.show("Could not start the personal ChatGPT launcher.")
    end
end

return M
