#
# Customizations for the DELL XPS 15 7590 Laptop
#

# Set resolution to something approaching readable
sudo xrandr --output eDP-1 --mode 2560x1440

#
# ACPI tables are broken for brightness control
#
# Followed steps in https://wiki.ubuntu.com/Kernel/Debugging/Backlight
# without success. A third-party xrandr wrapper can be used instead.
#
echo -e '\n' | sudo add-apt-repository ppa:apandada1/brightness-controller
sudo apt -y update
sudo apt install -y brightness-controller
