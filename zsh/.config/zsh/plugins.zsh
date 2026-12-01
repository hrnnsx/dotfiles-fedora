# ==========================================
# ZSH PLUGINS
# ==========================================

# Autosuggestions
export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#666666'
source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# Initialize syntax highlighting styles
typeset -gA ZSH_HIGHLIGHT_STYLES

# Vesper color palette
ZSH_HIGHLIGHT_STYLES[command]='fg=#a7c080,bold'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#83c092,bold'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#dbbc7f,bold'
ZSH_HIGHLIGHT_STYLES[function]='fg=#7fbbb3,bold'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#e67e80,bold'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#d699b6,bold'
ZSH_HIGHLIGHT_STYLES[path]='fg=#7fbbb3,underline'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#d4be98'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#d4be98'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=#d699b6'

# Syntax highlighting - always load last
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
