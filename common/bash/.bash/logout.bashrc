#
# Custom bash logout script
#

# when leaving the console clear the screen to increase privacy

kill $SSH_AGENT_PID

if [ "$SHLVL" = 1 ]; then
    [ -x /usr/bin/clear_console ] && /usr/bin/clear_console -q
fi
