---
name: lark-cli-setup
version: 1.1.0
description: "First-time Lark/Feishu CLI connection and token persistence. Guides from zero: install @larksuite/cli, initialize the Feishu/Lark app (appId/appSecret), OAuth login (user identity) or app identity (bot), and deploy a Device Flow token auto-refresh script. Trigger when the user wants to connect lark-cli for the first time, onboard a new teammate, troubleshoot an expired token, set up long-lived auto-refresh, or configure refresh_token."
---

# lark-cli connection & token persistence

This skill covers the full **lark-cli from zero to auto-refresh** flow: prepare the machine → install → app credentials → auth → token-persistence script → verify.

> **Scope**: this skill is CLI-only. MCP integration is out of scope.

---

## For the human (read this to the user first)

Most people running this are **non-coders**. Before touching any command, tell the user what to expect, in their language, roughly:

> "I'll set up the Lark CLI for you. A few things you'll see:
> 1. **Permission pop-ups** — when I run a command, Claude Code asks you to approve it. For the setup commands here, click **Allow once** (or **Yes**). Nothing here deletes data or spends money.
> 2. **A dedicated folder** — I'll make a folder `~/Downloads/Claude x Lark` and work inside it, so nothing clutters the rest of your machine.
> 3. **One browser/QR login** — near the end you'll either click a link or scan a QR with your phone's Lark app to approve access. That's the only truly manual step.
> 4. **If a step asks for your Mac password** (only when installing Homebrew), you type it into your **own Terminal window**, not into this chat. I never see or handle your device password.
> Ready? I'll start."

Do **not** dump raw commands on a non-coder. Run them yourself, explain each in one line, and pause at the human steps (App ID/Secret, the login approval).

> 🔐 **Password steps must NOT run through your Bash tool.** Anything that triggers a `sudo` / login-password prompt — installing **Homebrew**, `sudo apt-get`, `sudo dnf` — needs a real interactive terminal (a TTY). Your Bash tool has no TTY, so the prompt appears but the user **cannot type into it** and it hangs. For those commands: give the user the exact line and ask them to run it in **their own Terminal app**, warn that the password is **invisible while typing** (no dots/asterisks — that's normal, just type and press Enter), and wait for them to say it finished. Never ask the user to paste their device password into the chat, and never try to pipe it in — the OS `sudo` prompt is the only place it belongs, and it stays local.

**When you have to send a non-coder to their own terminal, relay this exactly:**
- **macOS** — Press `Cmd (⌘)`+`Space`, type `Terminal`, Enter. Paste the command (`Cmd+V`), Enter. At `Password:` type the **Mac login password** (nothing shows as you type — normal); at `Press RETURN to continue` press Enter.
- **Windows** — this kit runs on **WSL (Ubuntu)**, **not** native PowerShell/CMD (no bash/apt/brew there, so `install.sh` won't run). If the user is on native Windows, have them install WSL first (`wsl --install` in an admin PowerShell, reboot), then do everything inside Ubuntu. Open Start → type `Ubuntu` → Enter. Paste the command (right-click or `Ctrl+Shift+V`), Enter. At `[sudo] password for <name>:` type the **Ubuntu/WSL user password** (set when WSL was first installed), **not** the Windows login password. No Homebrew on Windows — use `sudo apt-get …` inside Ubuntu.

---

## Step 0: Prepare the machine & workspace

**0a. Create a dedicated working folder** (keeps everything tidy, gives the login QR a place to live):
```bash
mkdir -p ~/Downloads/"Claude x Lark" && cd ~/Downloads/"Claude x Lark"
```

**0b. Check prerequisites and install what's missing.** Needed: **Node.js ≥ 18** (with `npm`) and **python3**.
```bash
node -v ; npm -v ; python3 --version
```
If any are missing, install them. **Homebrew install and any `sudo` line need the user's device password → the user runs those in their own Terminal, not through your Bash tool** (see the 🔐 note above). `brew install …` / `npm …` after Homebrew exists need no password and are fine to run for them.

- **macOS with Homebrew:** `brew install node python`
- **macOS without Homebrew — install it first (walk the user through the browser):**
  1. Open **[brew.sh](https://brew.sh)** — the official Homebrew site.
  2. Under **"Install Homebrew"** there's a command box with a **copy button** (📋) on the right. Click it to copy the one line.
  3. Paste it into the terminal and press Enter. It will ask for your **Mac login password** (typing shows nothing — that's normal) and may say *"Press RETURN to continue"* — press Enter.
  4. When it finishes, it prints two `echo ... >> ~/.zprofile` lines under *"Next steps"* — run those so `brew` is on your PATH (or just open a new terminal).
  5. Then: `brew install node python`

  The exact command shown on brew.sh is:
  ```bash
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  ```
- **Debian/Ubuntu:** `sudo apt-get update && sudo apt-get install -y nodejs npm python3`
- **Fedora:** `sudo dnf install -y nodejs python3`

> `install.sh` in this repo does 0b automatically (it auto-installs via brew/apt/dnf, or prints the Homebrew one-liner if that's missing). Prefer running it; do the manual steps above only if the user asked to go step by step.

---

## Step 1: Install lark-cli

```bash
# public registry
npm install -g @larksuite/cli

# if your organization has a private npm registry, add --registry <your-registry-url>
```

Verify:
```bash
lark-cli --version   # expected: lark-cli version 1.x.x
```

---

## Step 2: Give the CLI an app

The CLI needs a Lark/Feishu **custom app** to talk through. There are two ways to get one. Before either, find out whether this machine already has one.

### 2a. Check what's already there

```bash
lark-cli config show
```

| What you see | What to do |
|---|---|
| An app is configured **and** `lark-cli auth status` shows `.identities.user.tokenStatus: valid` | Nothing to set up. Skip ahead to **Verify the connection**. |
| An app is configured, but user `tokenStatus` is `expired` / `needs_refresh`, or `.identities.user.status` is `missing` | A **login** problem, not a setup problem. Go straight to Step 4. Do **not** create a second app. |
| No app configured | Continue with Path A below. |

> ⚠️ **Never create an app just to "retry" a failed step.** Nothing in the CLI can delete an app once it exists in the tenant (`lark-cli config remove` only clears local config), so every stray attempt leaves an orphan app that a human has to hunt down in the console. Check `config show` first, every time.

### 2b. Path A (recommended): let the CLI create the app

`lark-cli config init --new` registers a new app through a browser flow. Nothing gets copied by hand, and the **App Secret never passes through the chat**; the CLI writes it straight to the Keychain (or, on Linux/WSL, to an encrypted local file).

```bash
# brand: `lark` (international) or `feishu` (China)
lark-cli config init --new --brand lark --lang en
```

**Two things matter for you as the agent:**
1. **The command blocks** until the user finishes in the browser. Run it in the **background** and pull the verification URL out of its output. Don't run it in the foreground and sit there until your tool times out.
2. **Give the user the URL as a clickable markdown hyperlink**, and offer the QR route too (same pattern as Step 4). Then end your turn and wait for them to confirm they approved it.

> 📌 **What the output looks like** (read from the v1.0.102 source, not yet captured from a live run). Everything the user needs goes to **stderr**, so redirect with `2>&1`. When run without a terminal it prints an ASCII QR, then a heading, then the URL alone on an indented line, then a "waiting" line. The heading and waiting text are **in Chinese even with `--lang en`** (`--lang` only sets the saved preference), so find the URL by its `https://`, not by the words around it. On success, stdout gets `{"appId": "cli_…", "appSecret": "****", "brand": "…"}`.

> 🔑 **Only if the org forbids App Secrets:** since v1.0.102, `lark-cli config init --new --private-key-jwt` registers an app that uses a locally held signing key instead. Don't offer it to a non-coder by default; the App Secret route above is fine.

If `--new` fails for any reason (the org blocks self-registration, the browser step errors, an older CLI lacks the flag), **do not retry it**. Each retry risks another orphan app. Move to Step 3.

### 2c. Path B: an app that already exists, or one that must be made by hand

Go to Step 3 instead when any of these is true:
- the team **already has an app** (ask an admin for the App ID + App Secret), or
- the org **doesn't allow** self-registered apps and wants one created and released in the console, or
- Path A failed.

---

## Step 3: Path B, using an existing app's credentials

The App ID/Secret are the "username/password" that lets the CLI talk to Lark. Walk the user through this slowly; a non-coder has never seen the developer console.

**Tell the user to do this in their browser.** Send the console link as a clickable hyperlink so one click lands them on the create-app page (pick the edition):

1. Open the developer console and log in with your normal Lark/Feishu account:
   - Lark (international): **[→ Create a custom app (open.larksuite.com)](https://open.larksuite.com/app)**
   - Feishu (China): **[→ Create a custom app (open.feishu.cn)](https://open.feishu.cn/app)**
2. On that page click the **Create custom app** button. Give it a name like `My Claude CLI` and any icon → **Create**.
3. You're now inside the app. On the left sidebar open **Credentials & Basic Info**.
4. Under **App Credentials** you'll see two values:
   - **App ID** — starts with `cli_...`, safe-ish to share.
   - **App Secret** — click the eye/**Reveal** to show it. **This is a password.**
5. Still on that page, open **Security Settings** (`…/app/<App ID>/safe`) and **turn ON "Refresh user_access_token"**, then **create and publish a new app version**. The toggle does nothing until a version containing it is published. Without both, Lark issues no refresh_token, whatever scopes are requested, and you'd have to log in again every ~2 hours.
6. **Enter both values in your own Terminal** (recommended, so the secret stays out of this chat): run `lark-cli config init`, choose **English** → **Enter app credentials yourself**, then fill in App ID, App Secret and Platform. Tell me when it says `App configured!`. If that's a hurdle, paste both here and I'll load them for you.

> ⚠️ The App Secret is a password. On macOS the CLI keeps it encrypted under `~/Library/Application Support/lark-cli/`, with the encryption key in your **login Keychain**, and `~/.lark-cli/config.json` stores only a reference to it (`"appSecret": {"source": "keychain", "id": "appsecret:cli_…"}`), never the value. On Linux/WSL it goes into an encrypted file under `~/.local/share/lark-cli/`, next to its key, readable only by your user. Either way I will **never** print it back to you, put it in logs, or save it to memory. If you accidentally paste it somewhere public, rotate it in the console.

> 🏢 **Not a workspace admin? Budget for a wait.** Depending on the org's settings, a self-created custom app may not be usable until the **tenant admin approves/enables it**, and sensitive scopes can need approval on top of that, so `auth login` (Step 4) may **fail until that lands**. It isn't universal: on at least one tenant every recommended scope came back auto-approved with no admin involved. Don't promise either outcome. If the wait does hit and the user isn't the admin:
> - Tell them to **request approval / release** in the console (there's usually a *"Request release"* / *"Version management"* action) and **ping their Lark admin** to approve it.
> - This is an **out-of-your-hands wait** — a human on the admin side must click approve. Set that expectation; don't loop retrying `auth login`. Pause setup and have the user come back once the admin confirms.
> - If Step 4 or a later command errors with a permissions problem, the CLI prints a **`console_url`** — hand that to the admin to enable the missing scope. (If the user *is* the admin, they can self-approve and continue immediately.)

**As the AI agent:** if the user entered them in Terminal, confirm with `lark-cli config show` and go to Step 4. Otherwise wait for the user to paste both values before running the command below. Do not proceed with placeholders.

### Load the credentials (no ugly interactive prompt)

Store the App ID/Secret **non-interactively**; this avoids the clunky prompt and keeps the secret off the process list (it's read from stdin):

```bash
# brand: `lark` (international) or `feishu` (China)
printf '%s' "<APP_SECRET>" | lark-cli config init \
  --app-id "<APP_ID>" --app-secret-stdin --brand lark --lang en
```

- Substitute the values the user pasted. Read the secret from a shell variable if you prefer, but **never echo it back**.
- ⚠️ Want a **brand new** app instead of an existing one? That's Path A in Step 2 (`config init --new`), not this command. `--new` never prompts for credentials, it registers an app in the tenant, and nothing in the CLI can delete one afterwards, so don't reach for it just because the line above failed.

Where the secret ends up: in an encrypted file, on macOS under `~/Library/Application Support/lark-cli/` (encryption key in the login Keychain), on Linux/WSL under `~/.local/share/lark-cli/` (encryption key in `master.key` beside it). On every platform `~/.lark-cli/config.json` holds only a `{"source": "keychain", "id": …}` reference, even on Linux. The CLI sets `0600` itself, so there's no `chmod` to run by hand. `lark-cli config keychain-downgrade` (macOS only) moves the encryption key out of the Keychain into a local file, for when Keychain access is blocked.

---

## Step 4: Authenticate

### Identity model

Two identities, switched via `--as`:

| Identity | How to obtain | Use for |
|----------|---------------|---------|
| `--as user` | via `auth login`, requires browser approval | the user's own calendar, drive, IM, mailbox |
| `--as bot` | no login needed, just appId + appSecret | app-level operations, the bot's own resources |

**Key differences:**
- A bot cannot see user resources (querying the agenda returns the bot's own empty calendar).
- A bot cannot act on behalf of the user (messages are sent as the app; docs it creates belong to the bot).
- A user scope needs both console approval **and** the user's `auth login`.
- **Never run `auth login` for a bot.**

### User authorization (pick one)

Everything in one approval. `--recommend` means **all** business domains (same as `--domain all`), not a small common set, so say so before the user approves:
```bash
lark-cli auth login --recommend
```

Specific scopes (least privilege):
```bash
lark-cli auth login --scope "calendar:calendar:readonly docx:document:readonly"
```

Only some business domains (a good middle ground if the user or org is wary of granting everything):
```bash
lark-cli auth login --domain calendar,docs,im
```

> If some requested scopes aren't granted, the login **still succeeds** but the command exits non-zero and lists them under `missing`. Check `lark-cli auth status` before calling it a failure, and don't loop on `auth login`.

**When acting as an AI agent**, use `--no-wait --json`, then **present the authorization URL to the user as a clickable markdown hyperlink** in your chat message — Claude Code renders it, so one click opens their browser. Don't just paste the raw URL. Example of what to send:

> **[👉 Click here to authorize Lark](PASTE_THE_VERIFICATION_URL)** — approve in the browser, then tell me "done".

Scopes from multiple logins accumulate (incremental authorization).

### QR-code authorization (recommended for non-terminal / remote users)

When the user would rather scan with their phone than log in on this computer, use Device Flow + a QR code. **Generate a PNG image and open it** — it's far cleaner than the ASCII block QR, which looks garbled in most terminals.

```bash
# 1) Start Device Flow, get device_code + verification_url (non-blocking)
OUT=$(lark-cli auth login --recommend --no-wait --json)
URL=$(echo "$OUT" | python3 -c "import sys,json;d=json.load(sys.stdin);print(d.get('verification_url',d.get('verificationUrl','')))")
CODE=$(echo "$OUT" | python3 -c "import sys,json;d=json.load(sys.stdin);print(d.get('device_code',d.get('deviceCode','')))")

# 2) Make a crisp QR PNG and open it in the image viewer (nice, scannable).
#    --output must be a RELATIVE path inside the current dir, so cd there first.
cd ~/Downloads/"Claude x Lark"
lark-cli auth qrcode "$URL" --output lark-login-qr.png --size 512
open lark-login-qr.png            # macOS (Linux: xdg-open)
# ASCII fallback only if PNG fails:  lark-cli auth qrcode "$URL" --ascii

# 3) User scans with the phone Lark app → approves, then complete the login
#    (blocks until approved or expired, so run it only AFTER the user confirms)
lark-cli auth login --device-code "$CODE" --json
```

Success looks like `"event": "authorization_complete"` (there is no `ok` field here). **Then check `refresh_token_issued`** (lark-cli ≥ 1.0.99). If it is `false`, this login dies in ~2h and auto-refresh can't work. Relay the `fix` and `settings_url` from the `no_refresh_token` object: someone with access to the app must turn on "Refresh user_access_token", publish a new app version, and then the user logs in once more.

**AI agent**: in your turn message, give the user BOTH — the clickable hyperlink (above) **and** a line telling them the QR image just opened (`~/Downloads/Claude x Lark/lark-login-qr.png`) to scan with their phone. Then end the turn; after they confirm, complete with `--device-code`. `lark-cli-ensure-auth` (interactive mode) already does this: on expiry it prints the clickable URL, opens a PNG QR, and opens the browser.

### Check status

```bash
lark-cli auth status
```

Returns JSON; the user token status is at **`.identities.user.tokenStatus`** (`valid` / `needs_refresh` / `expired`). Before the first login the field is absent and `.identities.user.status` is `missing`. `refreshExpiresAt` in the same object is the date the user will next have to log in by hand.
> ⚠️ Since CLI >= 1.0.5x this field is **nested** under `.identities.user`, no longer a top-level `.tokenStatus`.

---

## Step 5: Deploy the token auto-refresh + update-check scripts

A user token lasts ~2 hours. Cron jobs / background agents need automatic refresh. This skill ships two scripts plus a small shared library they both depend on:

- `lark-cli-ensure-auth` — unattended token refresh (Step 4's Device Flow, automated)
- `lark-cli-check-update` — throttled (~every 30 days) check for a newer `@larksuite/cli`
- `_lark_cli_lib.sh` — shared PATH-resolution + tokenStatus-parsing helpers; **both scripts source this file from their own directory, so it must be copied alongside them**

> ⚠️ **Set the expectation: the refresh window is ~7 days, rolling.** The access token lasts ~2h and the hook renews it silently, but the refresh_token itself expires roughly 7 days after the **last** refresh. Anyone who opens Claude Code at least once a week never sees a login screen again. Anyone back from a two-week holiday has to approve `auth login` once more. That is the design, not a broken setup, so tell the user up front rather than letting them find out.

### Install

```bash
# 1. create the directory if missing
mkdir -p ~/.local/bin

# 2. copy all three files from the skill (adjust the path to your skill location)
cp ~/.claude/skills/lark-cli-setup/scripts/lark-cli-ensure-auth  ~/.local/bin/
cp ~/.claude/skills/lark-cli-setup/scripts/lark-cli-check-update ~/.local/bin/
cp ~/.claude/skills/lark-cli-setup/scripts/_lark_cli_lib.sh      ~/.local/bin/
chmod +x ~/.local/bin/lark-cli-ensure-auth ~/.local/bin/lark-cli-check-update

# 3. make sure PATH includes ~/.local/bin
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc  # bash users: ~/.bashrc
source ~/.zshrc

# 4. wire both as Claude Code SessionStart hooks (install.sh does this automatically —
#    do it by hand only if you skipped install.sh) by adding to ~/.claude/settings.json:
#      "hooks": { "SessionStart": [
#        {"hooks": [{"type": "command", "command": "~/.local/bin/lark-cli-ensure-auth --quiet"}]},
#        {"hooks": [{"type": "command", "command": "~/.local/bin/lark-cli-check-update --quiet"}]}
#      ]}
```

### Usage

```bash
# call before Lark operations to ensure the token is usable
lark-cli-ensure-auth           # verbose
lark-cli-ensure-auth --quiet   # silent; also never opens a browser (safe for hooks/cron)

# check for a newer @larksuite/cli (throttled to ~once every 30 days)
lark-cli-check-update --quiet  # safe for hooks/cron; silent unless there's news
```

### Script logic

**lark-cli-ensure-auth:**
1. Read `lark-cli auth status` and parse `.identities.user.tokenStatus`.
2. `valid` → exit 0 immediately.
3. Otherwise attempt a silent refresh via a light user API call (uses the stored refresh_token, no browser).
4. Still not valid + `--quiet`/`--no-browser` → warn and exit 1 (do not open a browser).
5. Interactive → Device Flow: print a QR, open the browser, wait on `--device-code` (up to ~10 min), then re-check the token status. Warns if the login came back without a refresh_token.

**lark-cli-check-update:** skip instantly if checked within the last 30 days; otherwise compare the installed version against npm's `latest` and notify (or auto-update if `LARK_CLI_AUTO_UPDATE=1`). It uses `lark-cli update` only when the official skill pack is already installed, because that command **installs the whole pack globally** if none of it is there. Otherwise it updates the CLI alone through npm.

Prerequisite: the login carries a refresh_token (`refresh_token_issued: true` in Step 4). Requesting `offline_access` isn't enough by itself; the app needs the published "Refresh user_access_token" setting from Step 3.

---

## Verify the connection

```bash
# User identity: read your own info
lark-cli contact +get-user --as user

# User identity: list the agenda
lark-cli calendar +agenda --as user

# Bot identity: send a message
# (the bot must already be in that chat; confirm with the user, or add --dry-run to preview)
lark-cli im +messages-send --chat-id "<oc_…>" --text "hello" --as bot
```

> Note: shortcuts use a `+` prefix (e.g. `contact +get-user`). JSON output carries an `identity` field, and `lark-cli whoami` shows which identity is in effect. If something is off, `lark-cli doctor` checks config, login and connectivity in one go.

---

## Step 6 (optional but recommended): install the official Lark skill pack

`@larksuite/cli` ships ~25 official **agent skills** that let Claude actually *drive* Lark by talking — `lark-base`, `lark-doc`, `lark-sheets`, `lark-mail`, `lark-calendar`, `lark-im`, `lark-drive`, `lark-task`, `lark-wiki`, and more. Without them, this skill only gets the user *connected*; with them, "summarize my unread mail" or "add a row to that Base" actually work.

**This is opt-in — ask first, don't install silently.** The pack lands in `~/.claude/skills/` **globally** (affects every Claude Code project, not just Lark work), so let the user decide. Say something like: *"Want me to also install Lark's official skill pack (~25 skills) so I can work with your Base, Docs, Mail, Calendar, etc.? It adds them to your global Claude skills."*

If the user says yes:
```bash
npx skills add larksuite/cli -g -y
```

Then tell them to **restart Claude Code** so the new skills load. Check what's installed anytime with `npx skills ls -g` (`lark-cli skills list` shows what's bundled inside the CLI, installed or not). From then on `lark-cli update` keeps the CLI and the pack in step. (This only adds skills; it doesn't touch auth or the refresh hook.)

> Note: one of these, `lark-shared`, also covers auth/setup — it overlaps with this `lark-cli-setup` skill. They coexist fine: `lark-cli-setup` owns first-time onboarding + prerequisites + the unattended token-refresh hook (which the official pack does **not** provide); `lark-shared` is for day-to-day auth commands.

---

## Troubleshooting insufficient permissions

Error responses include useful fields:

| Field | Meaning |
|-------|---------|
| `missing_scopes` | list of missing scopes (satisfying any one of N is enough) |
| `console_url` | the app's scope-configuration page on the open platform |
| `hint` | a suggested fix command |

**Bot identity error**: send the `console_url` to the user and guide them to enable the scope on the open platform. Do not run `auth login`.

**User identity error**:
```bash
lark-cli auth login --scope "<missing_scope>"
```

---

## Security rules

- **Never** print `appSecret` / `accessToken` / `refreshToken` in plaintext to the terminal, logs, or memory.
- **Confirm intent** before any write/delete operation.
- Preview risky requests with `--dry-run` first.
- The App Secret and tokens are stored encrypted, not in `~/.lark-cli/config.json`; that file holds a reference (see Step 3). The CLI already restricts these files to your user. Don't loosen that.
- Never commit `~/.lark-cli/`, `~/.local/share/lark-cli/` or `~/Library/Application Support/lark-cli/` to Git.

---

## Completion self-check

Three signals of a successful setup:
1. `lark-cli --version` produces output.
2. `lark-cli auth status` shows `.identities.user.tokenStatus: valid`.
3. `lark-cli-ensure-auth` exits instantly when the token is valid, and refreshes unattended when it needs it.

All three passing means the CLI connection is ready.
