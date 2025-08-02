#!/usr/bin/env zsh
stow .

# Install Tmux Plugin Manager
PLUGINS_DIR="$XDG_CONFIG_HOME/tmux/plugins/tpm"
[ ! -d $PLUGINS_DIR ] && git clone https://github.com/tmux-plugins/tpm $PLUGINS_DIR
