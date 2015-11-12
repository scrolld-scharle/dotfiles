
::Install Useful Applications
call %~dp0InstallApplications.bat

::Copy default application configurations
copy %~dp0\.cmdrc.cmd %USERPROFILE%
copy %~dp0\ConEmu.xml %APPDATA%\.ConEmu.xml
::.bashrc
::.vimrc
::.vim directory

echo "Applications installed. Going to customize desktop and privacy settings"
echo "The user's desktop must be loaded and initialized before proceeding"
pause

::Nuke OneDrive
call %~dp0RemoveOneDrive.bat

::Remove default Windows Apps
powershell -NoProfile -ExecutionPolicy Bypass -Command "& '%~dp0RemoveDefaultApps.ps1'"

::Disable superfluous services
::powershell -NoProfile -ExecutionPolicy Bypass -Command "& '%~dp0DisableServices.ps1'"

::
::Set the Windows Explorer View Options for grown-ups
powershell -NoProfile -ExecutionPolicy Bypass -Command "& '%~dp0SetWindowsExplorerOptions.ps1'"

::Remove the Search bar and Task View from the taskbar
call %~dp0RemoveSearchBarAndTaskView.bat

::Set restrictive sharing (max privacy) options
powershell -NoProfile -ExecutionPolicy Bypass -Command "& '%~dp0SetPrivacyOptions.ps1'"

::Nuke cortana
::taskkill /F /T /IM SearchUI.exe
::ping 127.0.0.1 -n 2 > NUL 2>&1
::move "%SYSTEMROOT%\SystemApps\*Cortana*" "%SYSTEMROOT%\SystemApps\Cortana.disabled"

::Install Bootcamp drivers
%~dp0\Bootcamp\Bootcamp\Setup.exe

echo "Post-install customization complete"
pause
echo "Rebooting"
shutdown -t 0 -r -f
