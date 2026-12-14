-- Tells Rex the current folder (OSC 7) at each prompt, so Rex can track it, for example to
-- restore a session in the right folder. Only runs in Rex terminals (REX_BLOCK is set).
-- Prompt marks (OSC 133) come from Clink itself: terminal.shell_integration in clink_settings.

if not clink or not clink.promptfilter or not os.getenv("REX_BLOCK") then
    return
end

-- Runs after Starship's filter (priority 5) and puts the code in front of its prompt.
local rex_cwd = clink.promptfilter(100)

local function file_url(path)
    path = path:gsub("\\", "/")
    path = path:gsub("[^%w%-%._~/:]", function(c)
        return string.format("%%%02X", c:byte())
    end)
    return "file://" .. (os.getenv("COMPUTERNAME") or "localhost") .. "/" .. path
end

function rex_cwd:filter(prompt)
    -- \001 and \002 tell Clink the code takes no space on screen.
    return "\001\027]7;" .. file_url(os.getcwd()) .. "\027\\\002" .. prompt
end
