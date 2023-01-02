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

#
# Fix for Dell touchpads registering three separate devices
#
xfconf-query -c pointers -p "/PS2_Synaptics_TouchPad/Properties/Device_Enabled" --create --type int --set 0
xfconf-query -c pointers -p "/SYNA239300_06CB7A13_Mouse/Properties/Device_Enabled" --create --type int --set 0

# Fix screen flickering for Gen9 Intel processors (?!)
sudo sed -E -i 's/(GRUB_CMDLINE_LINUX_DEFAULT)=\"(.*)\"/\1=\"\2 i915.enable_dc=0 intel_idle.max_cstate=2\"/g' /etc/default/grub
sudo update-grub
