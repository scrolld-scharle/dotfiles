::
:: Perform equivalent of GNU stow for select packages under dotfiles
:: (the ones that are appropriate for Windows)
::

@echo off

:: Download and install the Chocolatey package manager (See chocolatey.org)
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex ((new-object net.webclient).DownloadString('https://chocolatey.org/install.ps1'))" && SET PATH=%PATH%;%ALLUSERSPROFILE%\chocolatey\bin

cd %USERPROFILE%

:: git (which included bash)
choco install git --params "/GitAndUnixToolsOnPath" --accept-license --confirm

del /f %USERPROFILE%\.gitconfig
mklink %USERPROFILE%\.gitconfig dotfiles\common\git\.gitconfig

del /f %USERPROFILE%\.bashrc
del /f %USERPROFILE%\.bash_profile
del /f %USERPROFILE%\.bash_history
mklink %USERPROFILE%\.bashrc dotfiles\common\bash\.bashrc
mklink %USERPROFILE%\.bash_profile dotfiles\common\bash\.bash_profile
rmdir %USERPROFILE%\.bash /s /q
mklink /D %USERPROFILE%\.bash dotfiles\common\bash\.bash

:: readline
del /f %USERPROFILE%\.inputrc
mklink %USERPROFILE%\.inputrc dotfiles\common\readline\.inputrc

:: ssh client config
::
:: Behave appropriately based on whether %USERPROFILE%\.ssh already exists
fsutil reparsepoint query ".ssh" >nul
if %ERRORLEVEL% equ 0 (
    rmdir %USERPROFILE%\.ssh /s /q
) else (
    del /f %USERPROFILE%\.ssh\config
)

if exist %USERPROFILE%\.ssh\nul (
    mklink %USERPROFILE%\.ssh\config dotfiles\common\ssh\.ssh\config
) else (
    mklink /D %USERPROFILE%\.ssh dotfiles\common\ssh\.ssh
)

:: cmd.exe and plink
choco install clink --accept-license --confirm
del /f %USERPROFILE%\.cmdrc.cmd
mklink %USERPROFILE%\.cmdrc.cmd dotfiles\windows\cmd\.cmdrc.cmd

:: ConEmu, put a link in user's USERPROFILE directory, and link to it from AppData
::
:: Clink compatability breaks (due to hook conflict) in version 15.8.14.0
:: Keep an eye out for a fix: https://github.com/Maximus5/ConEmu/issues/270
choco install conemu --version 15.8.13.0 --accept-license --confirm
del /f %APPDATA%\.ConEmu.xml
del /f %USERPROFILE%\.ConEmu.xml
mklink %USERPROFILE%\.ConEmu.xml dotfiles\windows\ConEmu\.ConEmu.xml
mklink %APPDATA%\.ConEmu.xml %USERPROFILE%\.ConEmu.xml

:: vim
choco install vim --accept-license --confirm
del /f %USERPROFILE%\.vimrc
del /f %USERPROFILE%\_viminfo
rmdir %USERPROFILE%\.vim /s /q
rmdir %USERPROFILE%\vimfiles /s /q
mklink %USERPROFILE%\.vimrc dotfiles\common\vim\.vimrc
mklink /D %USERPROFILE%\.vim dotfiles\common\vim\.vim

:: The vim included with git-bash is hobbled
SET GITVIMDIR=C:\Program Files\Git\usr\bin
IF EXIST "%GITVIMDIR%\vim.exe" move "%GITVIMDIR%\vim.exe" "%GITVIMDIR%\vim.exe._moved_to_allow_windows_git_"

:: install other useful applications
choco install 7zip f.lux google-chrome-x64 gow notepadplusplus rsync sumatrapdf sysinternals vlc --accept-license --confirm

:: Remove Windows OneDrive
set x86="%SYSTEMROOT%\System32\OneDriveSetup.exe"
set x64="%SYSTEMROOT%\SysWOW64\OneDriveSetup.exe"

taskkill /f /im OneDrive.exe > NUL 2>&1
ping 127.0.0.1 -n 5 > NUL 2>&1

if exist %x64% (
%x64% /uninstall
) else (
%x86% /uninstall
)
ping 127.0.0.1 -n 10 > NUL 2>&1

rd "%USERPROFILE%\OneDrive" /Q /S > NUL 2>&1
rd C:\OneDriveTemp /Q /S > NUL 2>&1
rd "%LOCALAPPDATA%\Microsoft\OneDrive" /Q /S > NUL 2>&1
rd "%PROGRAMDATA%\Microsoft OneDrive" /Q /S > NUL 2>&1

REG DELETE "HKEY_CLASSES_ROOT\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}" /f > NUL 2>&1
REG DELETE "HKEY_CLASSES_ROOT\Wow6432Node\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}" /f > NUL 2>&1

:: Remove the search bar and task view button on the taskbar
REG ADD HKCU\Software\Microsoft\Windows\CurrentVersion\Search /v SearchBoxTaskbarMode /t REG_DWORD /f /d 00000000
REG ADD HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced /v ShowTaskViewButton /t REG_DWORD /f /d 00000000

:: Remove the default Windows Metro apps
powershell -NoProfile -ExecutionPolicy Bypass %~dp0\install\RemoveDefaultApps.ps1

:: Add QuickLaunch shortcut for ConEmu
powershell -NoProfile -ExecutionPolicy Bypass %~dp0\install\QuickLaunchShortcuts.ps1

:: Set Windows Explorer configuration for grown ups
powershell -NoProfile -ExecutionPolicy Bypass %~dp0\install\SetWindowsExplorerOptions.ps1

:: Disable unneeded (and privacy-infringing) services
powershell -NoProfile -ExecutionPolicy Bypass %~dp0\install\DisableServices.ps1

:: Configure privacy options via Group Policy
powershell -NoProfile -ExecutionPolicy Bypass %~dp0\install\SetPrivacyOptions.ps1

