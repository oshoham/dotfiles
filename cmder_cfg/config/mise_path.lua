-- mise PATH hook for Cmder cmd tabs (Clink).
--
-- mise has no `mise activate` for cmd/Clink, so cmd tabs only had mise's shims. A shim runs
-- the real npm.cmd in an extra cmd.exe that Clink can't reach, which adds a second
-- "Terminate batch job (Y/N)?" prompt on Ctrl-C (see https://github.com/jdx/mise/discussions/10663).
--
-- This puts the real tool folders for the current directory (`mise bin-paths`) first on
-- PATH, so node/npm run directly in this tab. It refreshes when the directory changes and
-- after any `mise ...` command. The shims stay on PATH behind these folders as a fallback.
--
-- Only PATH is handled; [env] variables from mise config are not applied here.
-- If you edit a version file without changing directory, run `mise current` (or any mise
-- command) to refresh.

if not clink or not clink.onbeginedit or not os.setenv then
    return -- needs Clink 1.x
end

-- Cmder can load config\*.lua twice (Clink's profile dir and Cmder's loader); register once.
if __cmder_mise_path_hook then
    return
end
__cmder_mise_path_hook = true

-- Folders this hook prepended, kept in an env var so the state survives Lua reloads.
local STATE_VAR = "CMDER_MISE_PATHS"

local last_cwd = nil
local force = false

local function norm(p)
    return (p:gsub('"', ''):gsub("[\\/]+$", "")):lower()
end

local function split(s)
    local out = {}
    for item in (s or ""):gmatch("[^;]+") do
        table.insert(out, item)
    end
    return out
end

local function refresh()
    local h = io.popen('mise bin-paths 2>nul')
    if not h then
        return
    end
    local dirs = {}
    for line in h:lines() do
        line = line:gsub("%s+$", "")
        if line ~= "" and os.isdir(line) then
            table.insert(dirs, line)
        end
    end
    h:close()

    -- Drop what we added last time, and any copy of the folders we are about to add.
    local drop = {}
    for _, d in ipairs(split(os.getenv(STATE_VAR))) do
        drop[norm(d)] = true
    end
    for _, d in ipairs(dirs) do
        drop[norm(d)] = true
    end

    local parts = {}
    for _, d in ipairs(dirs) do
        table.insert(parts, d)
    end
    for _, entry in ipairs(split(os.getenv("PATH"))) do
        if not drop[norm(entry)] then
            table.insert(parts, entry)
        end
    end

    os.setenv("PATH", table.concat(parts, ";"))
    os.setenv(STATE_VAR, table.concat(dirs, ";"))
end

clink.onendedit(function(line)
    if line and (line:match("^%s*mise%s") or line:match("^%s*mise$")) then
        force = true
    end
end)

clink.onbeginedit(function()
    local cwd = os.getcwd()
    if force or cwd ~= last_cwd then
        force = false
        last_cwd = cwd
        refresh()
    end
end)
