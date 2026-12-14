@echo off
:: Startup for cmd tabs in Rex (replaces Cmder's init.bat and user_profile.cmd).
:: Rex opens it with: cmd.exe /k "%USERPROFILE%\.config\cmd\init.cmd"
:: (see AppData/Roaming/rex/init.lua in the dotfiles repo).

:: mise shims (fallback; ~/.config/clink/mise_path.lua puts the real tool folders first)
set "PATH=%LOCALAPPDATA%\mise\shims;%PATH%"

:: Unix tools from Git for Windows (ls, grep, less...). Last on PATH, so the Windows
:: find, sort and link still win.
if exist "%ProgramFiles%\Git\usr\bin" set "PATH=%PATH%;%ProgramFiles%\Git\usr\bin"

set "ANDROID_HOME=%LOCALAPPDATA%\Android\Sdk"
set "PATH=%PATH%;%ANDROID_HOME%\emulator;%ANDROID_HOME%\platform-tools"

set SSH_AUTH_SOCK=

doskey ls=ls --show-control-chars -F --color $*

:: Clink, with its settings and scripts in ~/.config/clink
set "CLINK_BAT="
for %%D in ("%ProgramFiles(x86)%\clink" "%ProgramFiles%\clink" "%LOCALAPPDATA%\Programs\clink") do (
    if not defined CLINK_BAT if exist "%%~D\clink.bat" set "CLINK_BAT=%%~D\clink.bat"
)
if defined CLINK_BAT (
    call "%CLINK_BAT%" inject --quiet --profile "%USERPROFILE%\.config\clink"
) else (
    echo init.cmd: Clink not found. Install it with: winget install chrisant996.Clink
)
set "CLINK_BAT="

:: cmd /k keeps this file's echo setting; turn it back on or the prompt disappears.
@echo on
