# shellcheck shell=bash
# Sourced from ~/.bashrc on Omarchy. Keeps Omarchy's bash environment, prompt,
# mise activation, and agent-account dispatchers intact while adding dev-setup's
# aliases, ripgrep defaults, and direnv hook.

if [[ -z "${AI_AGENT:-}${CLAUDECODE:-}" ]]; then
    export RIPGREP_CONFIG_PATH="${XDG_CONFIG_HOME:-$HOME/.config}/ripgrep/config"
    # shellcheck source=aliases.sh
    [[ -f "$HOME/.config/shell/aliases.sh" ]] && source "$HOME/.config/shell/aliases.sh"
fi

if command -v direnv >/dev/null 2>&1; then
    eval "$(direnv hook bash)"
fi
