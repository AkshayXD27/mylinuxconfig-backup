#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'

# Prompt styled after the Serpantinum Obsidian palette + Arch blue accent
PS1='\[\e[38;2;224;224;224m\]\u@\h\[\e[0m\]:\[\e[38;2;160;160;160m\]\w\[\e[0m\] \[\e[38;2;23;147;209m\]\$\[\e[0m\] '

# Arch logo + system info whenever an interactive bash shell starts
# (set NO_MOTD=1 to skip it)
if [[ -t 0 && "$TERM" != "dumb" && -z "${NO_MOTD:-}" && -x /usr/bin/fastfetch ]]; then
    fastfetch
fi
