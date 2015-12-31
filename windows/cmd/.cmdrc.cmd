:: cmd.exe init script, provided using /k %USERPROFILE%/.cmdrc
:: Suffix must be .cmd :(

@echo off

:: Simple "ver" prints empty line before Windows version
:: Use this construction to print just a version info
FOR /F "delims=#" %%v IN ('ver') DO @echo %%v

:: Now we form the command prompt

:: This will start prompt with `User@PC `
set ConEmuPrompt0=$E[32m$E]9;8;"USERNAME"$E\@$E]9;8;"COMPUTERNAME"$E\$S

:: Followed by colored `Path`
set ConEmuPrompt1=%ConEmuPrompt0%$E[92m$P$E[90m
if NOT "%PROCESSOR_ARCHITECTURE%" == "AMD64" (
  if "%PROCESSOR_ARCHITEW6432%" == "AMD64" if "%PROCESSOR_ARCHITECTURE%" == "x86" (
    :: Use another text color if cmd was run from SysWow64
    set ConEmuPrompt1=%ConEmuPrompt0%$E[93m$P$E[90m
  )
)

:: Spare `$E[90m` was specially added because of GitShowBranch.cmd
if "%ConEmuIsAdmin%" == "ADMIN" (
  set ConEmuPrompt2=$E[90m$$$$
) else (
  set ConEmuPrompt2=$E[90m$$
)

:: Finally reset color and add space
set ConEmuPrompt3=$E[m$S

if /I "%~1" == "/git" goto git
if /I "%~1" == "-git" goto git
goto no_git

:git
call "%~dp0GitShowBranch.cmd" /i
goto :EOF

:no_git
:: Set new prompt
PROMPT %ConEmuPrompt1%%ConEmuPrompt2%%ConEmuPrompt3%

:: If user has a bin/ subdirectory add it to PATH
if exist "%USERPROFILE%\bin" set PATH=%PATH%;%USERPROFILE%\bin
