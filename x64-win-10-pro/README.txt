Automatic provisioning of a Window 10 Pro 64 bit
================================================

0. Copy the contents of this directory to the root directory of a USB device.
   - Be sure to include the application-specific configurations that are referred
     to by SetupCommand.cmd
   - Also include the Bootcamp software if installing on a Mac device

1. Insert Windows installation media

2. Boot machine to bootloader prompt

3. Insert USB device containing files from this repository

4. Windows 10 will automatically provision with the following settings:
    a. Partitions
        - mandatory EFI partition
        - mandatory System partition
        - 100GB raw partition (for use as a raw-partition-access Linux VM)
        - The rest of the hard disk will be partitioned for Windows

    b. English US language, New York/EST timezone

    c. UAC disabled

    d. A Product Key (search for ProductKey in the XML to modify)

    e. A 'jigsaw' user in the administrator group

    f. The SetupCommand.cmd file at the root of the USB will be run upon first
       login. NOTE: The commands in this file start to run before the user's
       dekstop is initialized. Commands that uninstall default apps, for
       example, must wait until those apps have been initialized.

5. SetupCommand.cmd will run and perform the following:

    a. Installation of some sweet developer utilities:
        - The Chocolatey package manager
        - 7zip, GNU On Windows, Google Chrome, Git, Notepad++, Pidgin,
          Python 2.7 latest, SumatraPDF (a lightweight PDF viewer),
          SysInternals, Vlc, Vim
        - The ConEmu console, with a nice default configuration
          (Ctrl-T for new cmd.exe, Ctrl-Shift-T for new Administrator cmd.exe,
           Alt-T for new bash, Alt-Shift-T for new Administrator bash), as
          well as clink for bash-readline-like processing in cmd.exe

    b. Remove and stop the OneDrive application

    c. Remove default useless Windows apps

    d. Set Windows Explorer options for advanced users

    e. Restrict sharing of information by enforcing privacy settings

    f. Start the bootcamp driver installation

6. Manual steps, if desired:
    a. Install ipython
        - choco install pip (* this will fail to find easy_install)
        - change user's PATH to include %PYTHONHOME/Scripts
        - run choco install pip again (it should succeed)
        - pip install pyreadline
        - pip install ipython
