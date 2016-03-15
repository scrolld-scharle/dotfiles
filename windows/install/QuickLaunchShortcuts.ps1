#
# Add backing shortcuts for quick launch items
#
# The only opportunity to modify the user's quicklaunch bar is during the unattended oobe pass, 
# so keep the items below in sync with the in the "TaskBarLinks" component.
#

# Add backing shortcut for ConEmu
New-Item -ItemType SymbolicLink -Path "$env:USERPROFILE\AppData\Roaming\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar" -Name "ConEmu.lnk" -Value "$env:ConEmuDir\ConEmu64.exe"
