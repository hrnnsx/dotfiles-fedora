# Navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias dot='cd ~/dotfiles'

# Listing
alias ls='ls --color=auto'
alias ll='ls -lah'
alias la='ls -A'

# Utilities
alias cls='clear'
alias grep='grep --color=auto'

# Git
alias ga='git add'
alias gaa='git add --all'
alias gcm='git commit -m'
alias gp='git push'
alias gs='git status'
alias gd='git diff'
alias gds='git diff --staged'
alias gpl='git pull'
alias glog='git log --oneline --graph --decorate'
alias gco='git checkout'
alias gb='git branch'
alias gcb='git switch -c'
alias gundo='git restore'
alias gunstage='git restore --staged'
alias gstash='git stash'
alias gpop='git stash pop'
alias gfa='git fetch --all'

# Fedora / DNF
alias update='sudo dnf upgrade --refresh'
alias install='sudo dnf install'
alias remove='sudo dnf remove'
alias clean='sudo dnf clean all'

# System
alias shutdown='systemctl poweroff'
alias reboot='systemctl reboot'
alias suspend='systemctl suspend'
alias lock='hyprlock --config ~/.config/hypr/lock/hyprlock.conf'
alias logout="hyprctl dispatch 'hl.dsp.exit()'"

# Hyprland
alias hreload='hyprctl reload'
alias hmon='hyprctl monitors'
alias hwin='hyprctl clients'
alias hwork='hyprctl workspaces'

# System monitoring
alias services='systemctl --type=service --state=running'
alias failed='systemctl --failed'
alias journal='journalctl -p 3 -xb'
alias ports='ss -tulpn'
alias iplocal='ip -brief address'

# Projects
alias home='cd ~'
alias proj='cd ~/drive/projects'
alias wp='~/dotfiles/scripts/set-wallpaper'

# Tools
alias nikto='perl ~/tools/nikto/program/nikto.pl'

# Applications
alias qb='qutebrowser'

# VPS
alias vps='ssh root@191.222.32.65'
