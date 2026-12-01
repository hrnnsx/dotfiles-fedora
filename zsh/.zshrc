# Environment
export PATH="$HOME/.local/bin:$PATH"

# Custom configuration
ZSH_CONFIG="$HOME/.config/zsh"

[[ -f "$ZSH_CONFIG/aliases.zsh" ]] && source "$ZSH_CONFIG/aliases.zsh"
[[ -f "$ZSH_CONFIG/functions.zsh" ]] && source "$ZSH_CONFIG/functions.zsh"
[[ -f "$ZSH_CONFIG/keybindings.zsh" ]] && source "$ZSH_CONFIG/keybindings.zsh"

# Zoxide
eval "$(zoxide init zsh)"

# Starship
eval "$(starship init zsh)"

# Zsh plugins (load last)
[[ -f "$ZSH_CONFIG/plugins.zsh" ]] && source "$ZSH_CONFIG/plugins.zsh"
eval "$(mise activate zsh)"
