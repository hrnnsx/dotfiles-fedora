# Yazi: change directory after exiting
function y() {
    local tmp
    tmp="$(mktemp -t "yazi-cwd.XXXXXX")" || return

    yazi --cwd-file="$tmp" "$@"

    if [[ -f "$tmp" ]]; then
        local cwd
        cwd="$(<"$tmp")"

        if [[ -n "$cwd" && -d "$cwd" ]]; then
            cd -- "$cwd"
        fi
    fi

    rm -f -- "$tmp"
}

# VaultGuard: session-based authentication
typeset -g _VAULTGUARD_ACTIVE=0

function _vaultguard_cleanup() {
    if [[ "$_VAULTGUARD_ACTIVE" == 1 ]]; then
        if mountpoint -q "$HOME/Vault"; then
            echo "\nVaultGuard: unmounting..."

            fusermount3 -u "$HOME/Vault" || {
                echo "WARNING: Could not unmount Vault."
                return 1
            }
        fi

        _VAULTGUARD_ACTIVE=0
        echo "VaultGuard: session closed."
    fi
}

autoload -Uz add-zsh-hook
add-zsh-hook zshexit _vaultguard_cleanup

# Cleanup when terminal receives SIGHUP
TRAPHUP() {
    _vaultguard_cleanup
}

function vault() {
    local cipher="$HOME/.local/share/vaultguard/cipher"
    local mount="$HOME/Vault"

    if [[ ! -d "$cipher" ]]; then
        echo "VaultGuard: encrypted storage not found."
        return 1
    fi

    if [[ "$_VAULTGUARD_ACTIVE" != 1 ]]; then
        if mountpoint -q "$mount"; then
            echo "VaultGuard: already mounted by another session."
            return 1
        fi

        echo "VaultGuard: authentication required."

        if ! gocryptfs "$cipher" "$mount"; then
            echo "VaultGuard: authentication failed."
            return 1
        fi

        if ! mountpoint -q "$mount"; then
            echo "VaultGuard: mount failed."
            return 1
        fi

        _VAULTGUARD_ACTIVE=1
        echo "VaultGuard: authenticated for this terminal."
    fi

    command vault-cli "$@"
}
