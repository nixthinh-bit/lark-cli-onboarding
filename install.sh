#!/bin/bash
# lark-cli-onboarding installer
# One command to give Claude Code the ability to drive Lark/Feishu via the CLI.
#
#   git clone <this-repo> && cd lark-cli-onboarding && ./install.sh
#   # or:  curl -fsSL <raw-url>/install.sh | bash
#
# What it AUTOMATES:
#   1. Installs the official @larksuite/cli (latest) from npm
#   2. Installs the `lark-cli-setup` skill so Claude Code can guide/run the setup
#   3. Installs the token auto-refresh helper (lark-cli-ensure-auth)
#   4. Wires a Claude Code SessionStart hook so the USER token stays fresh (no browser pop)
#
# What it CANNOT automate (these need a human — same as any Lark tool):
#   - The first browser approval. `lark-cli config init --new` registers the app and
#     `lark-cli auth login --recommend` grants the scopes; both open a browser once.
#   - Supplying an existing App ID / App Secret, if the org forbids self-registered
#     apps or the team already has one (open.feishu.cn)

set -euo pipefail

# When run via `curl | bash`, BASH_SOURCE[0] points at nothing on disk, so we
# can't resolve our own directory to grab the skill files. Detect that case
# and fetch the repo into a temp dir instead.
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
else
  command -v git >/dev/null 2>&1 || { echo "git is required to install via curl | bash" >&2; exit 1; }
  SRC_DIR="$(mktemp -d)"
  trap 'rm -rf "$SRC_DIR"' EXIT
  printf '\033[1;36m▶\033[0m %s\n' "Fetching lark-cli-onboarding sources …"
  # Forks can point installs at themselves instead of upstream:
  #   LARK_CLI_ONBOARDING_REPO=https://github.com/<you>/lark-cli-onboarding.git \
  #     bash -c "$(curl -fsSL <your-raw-url>/install.sh)"
  : "${LARK_CLI_ONBOARDING_REPO:=https://github.com/nixthinh-bit/lark-cli-onboarding.git}"
  git clone --depth 1 -q "$LARK_CLI_ONBOARDING_REPO" "$SRC_DIR"
fi
SKILL_SRC="$SRC_DIR/skills/lark-cli-setup"
SKILL_DST="$HOME/.claude/skills/lark-cli-setup"
BIN_DST="$HOME/.local/bin"
ENSURE="$BIN_DST/lark-cli-ensure-auth"
UPDATER="$BIN_DST/lark-cli-check-update"
LIB="$BIN_DST/_lark_cli_lib.sh"
SETTINGS="$HOME/.claude/settings.json"

say()  { printf '\033[1;36m▶\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m✓\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!\033[0m %s\n' "$*"; }

# shellcheck source=skills/lark-cli-setup/scripts/_lark_cli_lib.sh
. "$SKILL_SRC/scripts/_lark_cli_lib.sh"

# --- 0. prerequisites (auto-install what's missing) ----------------------------
# We need Node.js >=18 (+npm) and python3. Rather than bail out, try to install
# them with whatever package manager the machine has. On macOS that means
# Homebrew; on Linux, apt/dnf/pacman. Homebrew itself needs a one-time password
# prompt, so if it's absent we print the exact command instead of forcing it.
OS="$(uname -s)"
# A `sudo` / Homebrew password prompt needs a real interactive terminal (TTY).
# If we're being run without one (e.g. an AI agent's non-interactive shell), the
# prompt would hang with nowhere to type. Detect that and print the command for
# the user to run themselves instead of freezing.
have_tty() { [ -t 2 ] || [ -t 0 ]; }
needs_manual_password() {
  warn "This step needs your device password, which must be typed in a real terminal."
  echo  "    Please run this yourself in your own Terminal window (the password stays on your machine;"
  echo  "    it is invisible while typing — that's normal — just type it and press Enter):"
  echo  "      $1"
  echo  "    Then re-run this installer."
}
pkg_install() { # pkg_install <brew-formula> <apt/dnf/pacman-pkg>
  local brewpkg="$1" linpkg="$2"
  if [ "$OS" = "Darwin" ]; then
    if command -v brew >/dev/null 2>&1; then
      say "Installing $brewpkg via Homebrew …"; brew install "$brewpkg"   # brew needs no sudo
    else
      warn "Homebrew is not installed — it's the simplest way to get $brewpkg on macOS."
      echo  "    Install Homebrew once from https://brew.sh (it asks for your Mac password — type it in"
      echo  "    your own Terminal; it's invisible as you type). Command:"
      echo  '      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
      echo  "    Then re-run this installer."
      return 1
    fi
  elif command -v apt-get >/dev/null 2>&1; then
    have_tty || { needs_manual_password "sudo apt-get update && sudo apt-get install -y $linpkg"; return 1; }
    say "Installing $linpkg via apt …"; sudo apt-get update -y && sudo apt-get install -y "$linpkg"
  elif command -v dnf >/dev/null 2>&1; then
    have_tty || { needs_manual_password "sudo dnf install -y $linpkg"; return 1; }
    say "Installing $linpkg via dnf …"; sudo dnf install -y "$linpkg"
  elif command -v pacman >/dev/null 2>&1; then
    have_tty || { needs_manual_password "sudo pacman -S --noconfirm $linpkg"; return 1; }
    say "Installing $linpkg via pacman …"; sudo pacman -S --noconfirm "$linpkg"
  else
    warn "No supported package manager found — install $linpkg manually, then re-run."
    return 1
  fi
}

MISSING=0
if ! command -v node >/dev/null 2>&1 || [ "$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)" -lt 18 ]; then
  warn "Node.js >= 18 not found."
  pkg_install node nodejs || MISSING=1
fi
command -v npm     >/dev/null 2>&1 || { pkg_install node npm || MISSING=1; }
command -v python3 >/dev/null 2>&1 || { pkg_install python python3 || MISSING=1; }

# re-check after any installs
command -v node    >/dev/null 2>&1 || { warn "Node.js still missing — install it and re-run.";  MISSING=1; }
command -v npm     >/dev/null 2>&1 || { warn "npm still missing — install Node.js and re-run.";  MISSING=1; }
command -v python3 >/dev/null 2>&1 || { warn "python3 still missing — install it and re-run.";   MISSING=1; }
[ "$MISSING" -eq 0 ] || { warn "Prerequisites incomplete. Fix the item(s) above, then re-run this installer."; exit 1; }
NODE_MAJOR="$(node -p 'process.versions.node.split(".")[0]')"
[ "$NODE_MAJOR" -ge 18 ] || { warn "Node.js >= 18 required (found $(node -v)). Upgrade it and re-run."; exit 1; }
ok "Prerequisites OK — node $(node -v), npm $(npm -v), python3 present."

# --- 1. install / update the official CLI --------------------------------------
say "Installing @larksuite/cli (latest) …"
npm install -g @larksuite/cli@latest >/dev/null 2>&1 || npm install -g @larksuite/cli@latest
# resolve where npm put the binary
lark_cli_resolve_path
CLI="$(command -v lark-cli || echo "$(npm config get prefix)/bin/lark-cli")"
ok "lark-cli: $("$CLI" --version 2>/dev/null || echo 'installed')"

# --- 2. install the skill ------------------------------------------------------
say "Installing the lark-cli-setup skill …"
mkdir -p "$SKILL_DST"
cp -R "$SKILL_SRC/." "$SKILL_DST/"
ok "Skill → $SKILL_DST"

# --- 3. install the token auto-refresh helper ----------------------------------
say "Installing token auto-refresh helper …"
mkdir -p "$BIN_DST"
cp "$SKILL_SRC/scripts/lark-cli-ensure-auth" "$ENSURE"
chmod +x "$ENSURE"
ok "Helper → $ENSURE"

# --- 3b. install the 30-day update-check helper --------------------------------
say "Installing the update-check helper (runs ~once every 30 days) …"
cp "$SKILL_SRC/scripts/lark-cli-check-update" "$UPDATER"
chmod +x "$UPDATER"
ok "Helper → $UPDATER"

# --- 3c. install the shared helper library (used by both scripts above) --------
cp "$SKILL_SRC/scripts/_lark_cli_lib.sh" "$LIB"
ok "Helper → $LIB"

# make sure ~/.local/bin is on PATH for future shells
case ":$PATH:" in
  *":$BIN_DST:"*) : ;;
  *)
    # Pick the rc file for the user's actual login shell ($SHELL), not the
    # shell this installer happens to be running under (always bash here,
    # since $BASH_VERSION is set by the interpreter regardless of $SHELL).
    case "$(basename "${SHELL:-}")" in
      zsh)  RC="$HOME/.zshrc" ;;
      bash) RC="$HOME/.bashrc" ;;
      *)    RC="$HOME/.profile" ;;
    esac
    if ! grep -qs '.local/bin' "$RC" 2>/dev/null; then
      printf '\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$RC"
      warn "Added ~/.local/bin to PATH in $RC — open a new terminal (or 'source $RC')."
    fi ;;
esac

# --- 4. wire the SessionStart hooks (idempotent, uses absolute paths) -----------
say "Wiring the Claude Code SessionStart hooks (token refresh + 30-day update check) …"
mkdir -p "$(dirname "$SETTINGS")"
[ -f "$SETTINGS" ] || echo '{}' > "$SETTINGS"
ENSURE="$ENSURE" UPDATER="$UPDATER" python3 - "$SETTINGS" <<'PY'
import json, os, shutil, sys
path = sys.argv[1]
# (marker-substring, command) pairs — each added once if not already present
wanted = [
    ("lark-cli-ensure-auth",  f'"{os.environ["ENSURE"]}" --quiet'),
    ("lark-cli-check-update", f'"{os.environ["UPDATER"]}" --quiet'),
]
# Never rewrite a settings file we can't parse: that would wipe the user's
# permissions, env and other hooks. Stop and let them fix it instead.
with open(path) as f:
    raw = f.read()
try:
    data = json.loads(raw) if raw.strip() else {}
except ValueError as e:
    sys.exit(f"{path} is not valid JSON ({e}). Fix it, then re-run this installer. Nothing was changed.")
if not isinstance(data, dict) or not isinstance(data.get("hooks", {}), dict):
    sys.exit(f"{path} has an unexpected shape. Add the hooks by hand or fix the file, then re-run.")
shutil.copyfile(path, path + ".bak")
hooks = data.setdefault("hooks", {})
ss = hooks.setdefault("SessionStart", [])
added = []
for marker, cmd in wanted:
    present = any(
        h.get("type") == "command" and marker in h.get("command", "")
        for grp in ss for h in grp.get("hooks", [])
    )
    if not present:
        ss.append({"hooks": [{"type": "command", "command": cmd}]})
        added.append(marker)
with open(path, "w") as f:
    json.dump(data, f, indent=2, ensure_ascii=False)
    f.write("\n")
print("hooks added: " + ", ".join(added) if added else "hooks already present")
PY
ok "SessionStart hook ready (runs '$ENSURE --quiet' — silent, never opens a browser)."

# --- 5. status + honest next steps ---------------------------------------------
echo
if [ "$(lark_cli_token_status)" = "valid" ]; then
  ok "Existing Lark auth detected — you're ready. Try: lark-cli contact +get-user --as user"
  # Only NOW (already connected) is it worth suggesting the official skill pack —
  # bringing it up before auth just clutters a first-timer's flow. Still opt-in:
  # these ~25 skills land in ~/.claude/skills globally (every project), so the
  # user chooses. Claude also offers this as Step 6 of the lark-cli-setup skill.
  if ! lark_cli_has_skill_pack; then
    echo
    say "Optional next: install the official Lark skill pack so Claude can drive Base / Docs /"
    echo "    Sheets / Mail / Calendar / IM by talking (~25 skills → ~/.claude/skills, all projects):"
    echo "        npx skills add larksuite/cli -g -y"
    echo "    …or just ask Claude Code to do it — the lark-cli-setup skill offers this step."
  fi
else
  warn "No Lark auth yet. One browser approval to go:"
  echo  "    lark-cli config show                                  # already set up? then you only need the login below"
  echo  "    lark-cli config init --new --brand lark   &&   lark-cli auth login --recommend"
  echo  "    (--new registers an app for you. Already have one, or your org forbids self-registered apps?"
  echo  "     Get the App ID/Secret from an admin at https://open.feishu.cn and run: lark-cli config init --app-id <ID> --app-secret-stdin)"
  echo  "    (on Feishu instead of Lark? use --brand feishu)"
  echo  "    …or just open Claude Code and say: \"kết nối giúp tôi lark-cli\" (the skill will walk you through it)."
fi
echo
ok "Done. Restart Claude Code so it picks up the new skill + hook."
