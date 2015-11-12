" Download and install the Chocolatey package manager (See chocolatey.org)
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex ((new-object net.webclient).DownloadString('https://chocolatey.org/install.ps1'))" && SET PATH=%PATH%;%ALLUSERSPROFILE%\chocolatey\bin

" Add useful applications using chocolatey
choco install dotnet3.5 dotnet4.5  --accept-license --confirm
choco install 7zip doxygen.portable f.lux google-chrome-x64 notepadplusplus pidgin sumatrapdf sysinternals vlc vim  --accept-license --confirm
choco install clink gow putty.portable --accept-license --confirm
choco install git --params "/GitAndUnixToolsOnPath" --accept-license --confirm 
choco install python2 --accept-license --confirm

" Clink compatability breaks (due to hook conflict) in version 15.8.14.0
" Keep an eye out for a fix: https://github.com/Maximus5/ConEmu/issues/270
choco install conemu --version 15.8.13.0 --accept-license --confirm 
