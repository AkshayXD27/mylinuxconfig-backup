# Fish config — Starship prompt + Arch system info on terminal startup.

# No default fish greeting; fastfetch handles the welcome screen.
set -g fish_greeting ""

# Starship prompt
if command -q starship
    starship init fish | source
end

# Show the Arch logo + system info whenever an interactive terminal opens.
# The compact badge logo fits even narrow windows, so it stays alongside Firefox
# or any other active app. Set NO_MOTD=1 to skip it.
if status is-interactive
    and test -t 0
    and test "$TERM" != dumb
    and not set -q NO_MOTD
    and command -q fastfetch
    fastfetch
end
