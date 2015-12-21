::
:: Perform equivalent of GNU stow for select packages under dotfiles
:: (the ones that are appropriate for Windows)
::

cd %USERPROFILE%

:: bash
del /f %USERPROFILE%\.bashrc
del /f %USERPROFILE%\.bash_profile
mklink %USERPROFILE%\.bashrc dotfiles\common\bash\.bashrc
mklink %USERPROFILE%\.bash_profile dotfiles\common\bash\.bash_profile
rmdir %USERPROFILE%\.bash /s /q
mklink /D %USERPROFILE%\.bash dotfiles\common\bash\.bash

:: cmd.exe and plink
del /f %USERPROFILE%\.cmdrc.cmd
mklink %USERPROFILE%\.cmdrc.cmd dotfiles\windows\cmd\.cmdrc.cmd

:: ConEmu, put a link in user's USERPROFILE directory, and link to it from AppData
del /f %APPDATA%\.ConEmu.xml
del /f %USERPROFILE%\.ConEmu.xml
mklink %USERPROFILE%\.ConEmu.xml dotfiles\windows\ConEmu\.ConEmu.xml
mklink %APPDATA%\.ConEmu.xml %USERPROFILE%\.ConEmu.xml

:: git
del /f %USERPROFILE%\.gitconfig
mklink %USERPROFILE%\.gitconfig dotfiles\common\git\.gitconfig

:: vim
del /f %USERPROFILE%\.vimrc
del /f %USERPROFILE%\_viminfo
rmdir %USERPROFILE%\.vim /s /q
rmdir %USERPROFILE%\vimfiles /s /q
mklink %USERPROFILE%\.vimrc dotfiles\common\vim\.vimrc
mklink /D %USERPROFILE%\.vim dotfiles\common\vim\.vim

:: The vim included with git-bash is hobbled
SET GITVIMDIR=C:\Program Files\Git\usr\bin
IF EXIST "%GITVIMDIR%\vim.exe" move "%GITVIMDIR%\vim.exe" "%GITVIMDIR%\vim.exe._moved_to_allow_windows_git_"

:: Link ctags and cscope for taglist/tagbar vim plugin support
SET GOWDIR=C:\Program Files (x86)\Gow\bin
IF EXIST "%GOWDIR%" (
    mklink %GOWDIR\ctags.exe dotfiles\windows\bin\ctags-5.7\ctags.exe
    mklink %GOWDIR\cscope.exe dotfiles\windows\bin\cscope-16.0a\cscope.exe
)


