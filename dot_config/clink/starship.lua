-- Starship prompt for cmd tabs (https://starship.rs/guide/, needs Clink 1.2.30+).
-- Config: ~/.config/starship.toml. Without starship on PATH, cmd keeps Clink's default prompt.

local h = io.popen("starship init cmd 2>nul")
local init = h and h:read("*a") or ""
if h then
    h:close()
end
if init ~= "" then
    load(init)()
end
