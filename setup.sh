#!/usr/bin/env bash
set -euo pipefail

SPINNER_FRAMES=(⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏)
SPINNER_PID=""
RAW_BASE="https://raw.githubusercontent.com/wazzzy/cc/main"

start_spinner() {
  local msg="$1"
  (
    i=0
    while true; do
      printf "\r${SPINNER_FRAMES[$((i % ${#SPINNER_FRAMES[@]}))]} %s" "$msg"
      i=$((i + 1))
      sleep 0.08
    done
  ) &
  SPINNER_PID=$!
}

stop_spinner() {
  local status=$1 msg="$2"
  kill "$SPINNER_PID" 2>/dev/null
  wait "$SPINNER_PID" 2>/dev/null || true
  SPINNER_PID=""
  if [ "$status" -eq 0 ]; then
    printf "\r✓ %s\n" "$msg"
  else
    printf "\r✗ %s\n" "$msg"
  fi
}

run_step() {
  local label="$1" success_msg="$2" fail_msg="$3"
  shift 3
  start_spinner "$label"
  local err
  err=$("$@" 2>&1) && rc=0 || rc=$?
  stop_spinner $rc "$([ $rc -eq 0 ] && echo "$success_msg" || echo "$fail_msg")"
  if [ $rc -ne 0 ]; then
    printf "  Error: %s\n" "$err"
    exit 1
  fi
}

warn_step() {
  local label="$1" success_msg="$2" warn_msg="$3"
  shift 3
  start_spinner "$label"
  local err
  err=$("$@" 2>&1) && rc=0 || rc=$?
  if [ $rc -eq 0 ]; then
    stop_spinner 0 "$success_msg"
  else
    kill "$SPINNER_PID" 2>/dev/null
    wait "$SPINNER_PID" 2>/dev/null || true
    SPINNER_PID=""
    printf "\r⚠ %s\n" "$warn_msg"
    printf "  %s\n" "$err"
  fi
}

install_claude_code() {
  curl -fsSL https://claude.ai/install.sh | bash > /dev/null 2>&1
}

configure_path() {
  local entry='export PATH="$HOME/.local/bin:$PATH"'
  if ! grep -qF '.local/bin' ~/.zshrc 2>/dev/null; then
    echo "$entry" >> ~/.zshrc
  fi
}

write_claude_md() {
  mkdir -p ~/.claude
  cat > ~/.claude/CLAUDE.md << 'CONTENT'
- In all interactions and commit messages, be extremely concise and sacrifice grammer for the sake of concision.
- Never add Co-Authored-By or attribution trailers to commit messages.

## Plans

- At the end of each plan, give me a list of unresolved questions to answer, if any. Make the questions extremely concise. Sacrifice grammer for the sake of concision.
- Make the plan multi-phase after all the unresolved questions are resolved.
CONTENT
}

install_statusline() {
  command -v npm > /dev/null 2>&1 || { echo "npm not found; install Node.js first"; return 1; }
  npm install -g ccstatusline > /dev/null 2>&1
}

write_statusline_settings() {
  mkdir -p ~/.config/ccstatusline
  curl -fsSL "$RAW_BASE/src/statusline/settings.json" -o ~/.config/ccstatusline/settings.json
}

# Merge the statusLine key into ~/.claude/settings.json, preserving every other key.
wire_statusline() {
  command -v python3 > /dev/null 2>&1 || { echo "python3 not found"; return 1; }
  python3 - << 'PY'
import json
from pathlib import Path

path = Path.home() / ".claude" / "settings.json"
raw = path.read_text() if path.exists() else ""
settings = json.loads(raw) if raw.strip() else {}
settings["statusLine"] = {
    "type": "command",
    "command": "ccstatusline",
    "padding": 0,
    "refreshInterval": 10,
}
path.parent.mkdir(parents=True, exist_ok=True)
path.write_text(json.dumps(settings, indent=2) + "\n")
PY
}

main() {
  run_step "Installing CC..." "CC installed..." "Claude Code install failed" install_claude_code
  run_step "Configuring PATH..." "PATH configured..." "PATH config failed" configure_path
  run_step "Writing CLAUDE.md..." "CLAUDE.md written..." "CLAUDE.md write failed" write_claude_md
  warn_step "Installing statusline..." "statusline installed..." "statusline install skipped" install_statusline
  warn_step "Writing statusline prefs..." "statusline prefs written..." "statusline prefs skipped" write_statusline_settings
  warn_step "Wiring statusline..." "statusline wired..." "statusline wiring skipped" wire_statusline
  echo ""
  echo "Setup complete. Run 'source ~/.zshrc' or open a new terminal."
}

main
