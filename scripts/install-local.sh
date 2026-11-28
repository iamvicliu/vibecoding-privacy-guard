#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
AUDIT_SCRIPT="${REPO_DIR}/scripts/audit.sh"
SKILL_SRC="${REPO_DIR}/skills/vibecoding-privacy-guard"

USE_COPY=0
CUSTOM_RC=""

usage() {
  cat <<'EOF'
Usage: install-local.sh [options]

Register vibecoding-privacy-guard locally as:
  1. Global CLI commands in $HOME/.local/bin (privacy-guard, vibecoding-privacy-guard)
  2. Global environment variables (VIBECODING_PRIVACY_GUARD_DIR, VIBECODING_PRIVACY_GUARD_SCRIPT)
  3. Global Agent Skill across installed AI coding tools (Claude Code, Codex, Antigravity, .agents)

Options:
  --copy              Copy skill files instead of symlinking (helpful for Syncthing/cloud sync)
  --shell-rc <file>   Also append global env vars to an extra shell rc file
  -h, --help          Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --copy)
      USE_COPY=1
      shift
      ;;
    --shell-rc)
      CUSTOM_RC="${2:-}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ ! -f "$AUDIT_SCRIPT" ]]; then
  echo "Error: audit.sh not found at $AUDIT_SCRIPT" >&2
  exit 1
fi
if [[ ! -f "${SKILL_SRC}/SKILL.md" ]]; then
  echo "Error: SKILL.md not found at ${SKILL_SRC}/SKILL.md" >&2
  exit 1
fi

chmod +x "$AUDIT_SCRIPT" "${REPO_DIR}/scripts/install-local.sh"

# 1. Global CLI commands in ~/.local/bin
BIN_DIR="${HOME}/.local/bin"
mkdir -p "$BIN_DIR"
ln -sfn "$AUDIT_SCRIPT" "${BIN_DIR}/privacy-guard"
ln -sfn "$AUDIT_SCRIPT" "${BIN_DIR}/vibecoding-privacy-guard"

# 2. Global environment variables in shell rc files (idempotent)
append_env_if_missing() {
  local rc_file="$1"
  mkdir -p "$(dirname "$rc_file")"
  touch "$rc_file"

  if ! grep -qE '(^|[:"'\''])\$HOME/\.local/bin(:|"|'\''|$)|/\.local/bin(:|"|'\''|$)' "$rc_file" 2>/dev/null; then
    printf '\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$rc_file"
  fi

  if ! grep -q 'VIBECODING_PRIVACY_GUARD_DIR=' "$rc_file" 2>/dev/null; then
    cat >> "$rc_file" <<EOF

# vibecoding-privacy-guard global env
export VIBECODING_PRIVACY_GUARD_DIR="${REPO_DIR}"
export VIBECODING_PRIVACY_GUARD_SCRIPT="${AUDIT_SCRIPT}"
EOF
  fi
}

RC_TARGETS=()
if [[ -n "$CUSTOM_RC" ]]; then
  RC_TARGETS+=("$CUSTOM_RC")
elif [[ "$(uname -s)" == "Darwin" || -n "${ZSH_VERSION:-}" || -f "${HOME}/.zshrc" || -f "${HOME}/.zprofile" ]]; then
  RC_TARGETS+=("${HOME}/.zshrc" "${HOME}/.zprofile")
else
  RC_TARGETS+=("${HOME}/.bashrc" "${HOME}/.profile")
fi

for rc in "${RC_TARGETS[@]}"; do
  append_env_if_missing "$rc"
done

# 3. Install global Skill across detected AI coding tools
SKILL_TARGETS=()
[[ -d "${HOME}/.claude" ]] && SKILL_TARGETS+=("${HOME}/.claude/skills")
[[ -d "${HOME}/.codex" ]] && SKILL_TARGETS+=("${HOME}/.codex/skills")
[[ -d "${HOME}/.gemini/config" ]] && SKILL_TARGETS+=("${HOME}/.gemini/config/skills")
[[ -d "${HOME}/.agents" ]] && SKILL_TARGETS+=("${HOME}/.agents/skills")
if [[ "${#SKILL_TARGETS[@]}" -eq 0 ]]; then
  SKILL_TARGETS+=("${HOME}/.agents/skills")
fi

INSTALLED_SKILLS=()
for parent_dir in "${SKILL_TARGETS[@]}"; do
  mkdir -p "$parent_dir"
  dest="${parent_dir}/vibecoding-privacy-guard"
  if [[ "$USE_COPY" -eq 1 ]]; then
    rm -rf "$dest"
    mkdir -p "$dest"
    cp -R "${SKILL_SRC}/." "$dest/"
  else
    if [[ -d "$dest" && ! -L "$dest" ]]; then
      rm -rf "$dest"
    fi
    ln -sfn "$SKILL_SRC" "$dest"
  fi
  INSTALLED_SKILLS+=("$dest")
done

echo "=== vibecoding-privacy-guard local setup complete ==="
echo "Global commands:"
echo "  - ${BIN_DIR}/privacy-guard -> ${AUDIT_SCRIPT}"
echo "  - ${BIN_DIR}/vibecoding-privacy-guard -> ${AUDIT_SCRIPT}"
echo "Global env vars added to:"
for rc in "${RC_TARGETS[@]}"; do
  echo "  - ${rc}"
done
echo "  VIBECODING_PRIVACY_GUARD_DIR=${REPO_DIR}"
echo "  VIBECODING_PRIVACY_GUARD_SCRIPT=${AUDIT_SCRIPT}"
echo "Global Skill installed at:"
for sk in "${INSTALLED_SKILLS[@]}"; do
  echo "  - ${sk}"
done
echo "Next step: run 'source ${RC_TARGETS[0]}' in existing terminals (or open a new shell / new agent chat)."
