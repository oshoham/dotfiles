-- Rex config (managed by chezmoi): https://www.superlogical.com/rex/docs/customize/config.md
-- Rex doesn't watch this file. After `chezmoi apply`, run `rex config reload`;
-- `rex config check` reports problems.

-- New tab running cmd.exe with Clink, Starship and the PATH setup in ~/.config/cmd/init.cmd.
-- Rex's default shell stays PowerShell; this is an extra option, in the command palette and
-- on Ctrl+Shift+Alt+T.
rex.action{
    name        = "cmd_tab",
    title       = "New cmd Tab",
    description = "Open a tab running cmd.exe with Clink (~/.config/cmd/init.cmd).",
    run         = function(ctx, args)
        local window, err = rex.session.new_window{
            layout = rex.layout.block{
                flavor  = "com.superlogical.terminal.shell",
                options = {
                    -- cmd expands %USERPROFILE% itself when it runs the /k command.
                    command = { "cmd.exe", "/k", [[%USERPROFILE%\.config\cmd\init.cmd]] },
                    shell   = "none",
                },
            },
        }
        if err ~= nil then
            error(err, 0)
        end
        return { window_id = window and window.window_id }
    end,
}

rex.bind("ctrl+shift+alt+t", "cmd_tab")
