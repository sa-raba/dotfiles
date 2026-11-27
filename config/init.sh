# Add local bin to PATH
export PATH="$HOME/.local/bin:$PATH"

# Use UTF-8 locale for Japanese input/output in the container
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

# Initialize tools
source <(fzf --bash)
eval "$(starship init bash)"

# Volta (Fast Node Manager)
export VOLTA_HOME="$HOME/.volta"
export PATH="$VOLTA_HOME/bin:$PATH"

# Update Codex before launching it. In containers, keep its shared auth/config
# separate from per-workspace HOME data.
codex() {
  npm i -g @openai/codex && \
  if [[ "${CODEX_CONTAINER:-}" == "1" && -n "${CODEX_AGENT_BASE:-}" ]]; then
    HOME="$CODEX_AGENT_BASE" \
      CODEX_HOME="$CODEX_AGENT_BASE/.codex" \
      command codex "$@"
  else
    command codex "$@"
  fi

}

# Aliases
de() {
  local name
  name=$(docker ps --format "{{.Names}} {{.Image}}" | grep "$1" | awk '{print $1}' | head -1)
  docker exec -it "$name" bash || docker exec -it "$name" sh
}

dce() {
  docker compose exec "${1:-app}" bash
}

dc_help() {
  echo "Usage:"
  echo "  dcu [TAG]  Start containers"
  echo "  dcb [TAG]  Open bash"
  echo "  dcs [TAG]  Stop containers"
  echo "  dcd [TAG]  Stop and remove containers"
  echo "  TAG: a devbox tag, for example python3.13-go1.26"
  echo "  Without TAG, select a locally built devbox image"
}

dc_select() {
  local selected
  selected="$({ docker image ls --format '{{.Tag}}' devbox \
    | awk '$0 != "<none>"' \
    | sort -V; } | fzf --height 40% --reverse --prompt='Runtime > ')" || return 1

  [[ -n "$selected" ]] || return 1
  DC_RUNTIME="$selected"
}

dc_use() {
  if [[ $# -eq 1 ]]; then
    DC_RUNTIME="$1"
  elif [[ -z "${DC_RUNTIME:-}" ]]; then
    dc_select || return 1
  fi
}

dc() {
  [[ $# -ge 2 ]] || { dc_help; return 1; }

  local runtime="$1"
  shift

  local project_name
  project_name="$(basename "$PWD" | tr '[:upper:]' '[:lower:]')"

  if [[ ! "$runtime" =~ ^[a-zA-Z0-9_][a-zA-Z0-9_.-]{0,127}$ ]]; then
    echo "Specify a devbox tag, for example python3.13-go1.26." >&2
    return 1
  fi

  CODEX_IMAGE="devbox:${runtime}" \
    docker compose \
      -p "$project_name" \
      -f "${HOME}/dotfiles/docker/docker-compose.yml" \
      "$@"
}

dcu() {
  [[ $# -le 1 ]] || { dc_help; return 1; }
  dc_use "$@" || return 1
  dc "$DC_RUNTIME" up -d
}

dcb() {
  [[ $# -le 1 ]] || { dc_help; return 1; }
  dc_use "$@" || return 1
  dc "$DC_RUNTIME" exec app bash
}

dcs() {
  [[ $# -le 1 ]] || { dc_help; return 1; }
  dc_use "$@" || return 1
  dc "$DC_RUNTIME" stop
}

dcd() {
  [[ $# -le 1 ]] || { dc_help; return 1; }
  dc_use "$@" || return 1
  dc "$DC_RUNTIME" down
}

alias cat='bat'
alias ls='eza --icons --git'
alias ll='eza -al --icons --git'
alias tree='eza --tree --icons'
alias find='fd'
alias ld='lazydocker'
alias lg='lazygit'
alias agyd='agy --dangerously-skip-permissions'
alias zj='zellij'
alias zjm='zellij action override-layout --retain-existing-terminal-panes --apply-only-to-active-tab ~/.config/zellij/layouts/main.kdl'
alias mount-g='~/dotfiles/config/mount_g.sh'

# Project helpers
dotfiles_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [ -f "$dotfiles_root/poml/init.sh" ]; then
	source "$dotfiles_root/poml/init.sh"
fi

# Editor
export EDITOR=hx
export VISUAL=hx

# Yazi wrapper for directory change on quit
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}

# AWS
export AWS_PAGER=""

# AI Agents
export TERM=xterm-256color

# zoxide should be initialized at the end of the shell configuration
eval "$(zoxide init bash)"
