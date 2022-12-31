#
# Customizations for the DELL XPS 15 7590 Laptop
#


#
# Setting a persistent resolution is tricky, xrandr is ephemeral.
# The display settings app needs to be opened to setup initial xfconf values
# at which time the values can be set persistently.
xrandr -s 2560x1440
(xfce4-display-settings &) && sleep 2s && pkill --signal SIGKILL xfce4-display
xfconf-query -c displays -p /Default/eDP-1/Resolution --create --type string --set "2560x1440"

#
# ACPI tables are broken for brightness control
#
# Followed steps in https://wiki.ubuntu.com/Kernel/Debugging/Backlight
# without success. A third-party xrandr wrapper can be used instead.
#
sudo add-apt-repository -y ppa:apandada1/brightness-controller
sudo apt -y update
sudo apt install -y brightness-controller
