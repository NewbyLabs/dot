# Added by LM Studio CLI (lms)
export PATH="$PATH:$HOME/.cache/lm-studio/bin"

### MANAGED BY RANCHER DESKTOP START (DO NOT EDIT)
export PATH="$HOME/.rd/bin:$PATH"
### MANAGED BY RANCHER DESKTOP END (DO NOT EDIT)

## Add postgres to path
export PATH="/opt/homebrew/opt/postgresql@17/bin:$PATH"

## Add Neovim to PATH
export PATH="$HOME/neovim/bin:$PATH"
eval "$(/opt/homebrew/bin/brew shellenv)"
