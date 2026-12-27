# Connect Claude to Lark

**English** | [Tiếng Việt](./README.vi.md)

> Tell Claude what you need in plain words, and it does the work in Lark/Feishu for you. No coding required.

![status](https://img.shields.io/badge/status-active-brightgreen)
![platform](https://img.shields.io/badge/platform-macOS%20%7C%20Linux%20%7C%20Windows%20(WSL)-blue)
![license](https://img.shields.io/badge/license-MIT-yellow)

**Contents:** [Why connect](#why) · [What you can do](#what) · [What you need](#need) · [How to install](#install) · [If something goes wrong](#help) · [Technical details](#tech)

---

<a id="why"></a>
## 1. Why connect them?

Normally, to get Claude's help with something in Lark, you open Lark, copy the content, paste it into Claude, then copy the result back. Once connected, Claude reads and writes in Lark itself, and you just say what you want.

```mermaid
flowchart LR
    A["You<br/>say what you need"] --> B["Claude Code<br/>works out the steps"]
    B --> C["Lark CLI<br/>Lark's official bridge"]
    C --> D["Your Lark<br/>mail, calendar, docs, Base"]
    D -. "result" .-> A
```

**What is a CLI?** A small program, made by Lark itself, that takes typed commands instead of clicks. Claude types them for you, so there are no commands to learn.

**What does this kit add?** It installs everything needed, walks you through login, and keeps the connection alive so you don't have to log in again every 2 hours.

---

<a id="what"></a>
## 2. What can you do once connected?

| Area | You can say |
|------|-------------|
| 📅 Calendar | *"What's on my calendar today?"* |
| 📧 Mail | *"Summarize my unread emails."* |
| 📄 Docs | *"Create a doc called 'Weekly Plan' with 3 bullet points."* |
| 📊 Base | *"Add a new customer row to this Base."* |
| ✅ Tasks | *"List my tasks that are due soon."* |
| 💬 Messages | *"Draft a meeting reminder for the project group and show me first."* |

Claude uses your own permissions, so it only sees what you can see in Lark. It can make mistakes: read carefully before you let it send, change or delete anything.

---

<a id="need"></a>
## 3. What do you need?

- [ ] **A paid Claude account** (Pro or higher) with **Claude Code installed**: [install it here](https://claude.com/claude-code)
- [ ] **A working Lark or Feishu account**
- [ ] **A Mac, Linux, or Windows computer with WSL** ([how on Windows?](#terminal))
- [ ] *(Recommended)* **Your phone signed in to Lark**, to scan a QR code

**Do you need an admin?** Usually not. You do if your company blocks self-made apps, requires app approval, or your team already shares an app. Claude tells you if that happens and what to ask for.

---

<a id="install"></a>
## 4. How to install

```mermaid
flowchart LR
    S1["1. Paste one sentence<br/>into Claude Code"] --> S2["2. Click allow<br/>when asked"]
    S2 --> S3["3. Approve in Lark<br/>click a link or scan a QR"]
    S3 --> S4["4. Restart<br/>Claude Code"]
```

**Step 1.** Open Claude Code, paste this and press Enter:

```
Clone https://github.com/nixthinh-bit/lark-cli-onboarding for me, then connect lark-cli by following its instructions.
```

**Step 2.** Claude asks before it runs a command. Read it, then click **Allow once**. The setup commands here don't delete data or cost money.

**Step 3.** Claude gives you a link and a QR code. Click the link or scan it with your phone, then approve in Lark. There are usually two approvals: one to create the app, one to log in. By default Claude asks for access to every area of Lark. For less, say so first, for example *"only ask for calendar and docs"*.

**Step 4.** Restart Claude Code, then try: *"What's on my calendar today?"*

> **Worth adding:** Claude will offer to install Lark's official skill pack, which makes it better at Base, docs, mail and more. It applies to every Claude Code project on your computer, so the choice is yours.

> 🔐 **Passwords:** if your computer asks for a password, type it in your own Terminal window, never in the chat with Claude. Nothing shows as you type; that's normal.

---

<a id="help"></a>
## 5. If something goes wrong

| You see | Do this |
|---------|---------|
| Lark asks you to log in after more than a week away | That's normal. Say *"Log in to Lark with a QR code"* |
| You have to log in about every 2 hours | Tell Claude: *"Check why Lark isn't renewing my login"*. Usually the app is missing a setting, and Claude shows you where to turn it on |
| A missing-permission message | Send the message to Claude. An admin may need to approve it |
| Your Mac says Homebrew is missing | Go to [brew.sh](https://brew.sh), copy the install command, paste it into Terminal, then tell Claude to continue |
| You want to remove it | Say *"Uninstall lark-cli-onboarding for me"* |

<a id="terminal"></a>
<details>
<summary>📖 How to open a Terminal, use Windows, and which password to type (click to expand)</summary>

**On macOS**
1. Press `Cmd (⌘)` + `Space` → type `Terminal` → Enter. (Or: Finder → Applications → Utilities → Terminal.)
2. **Paste** the command you were given (e.g. the Homebrew command copied from [brew.sh](https://brew.sh)) with `Cmd + V` → Enter.
3. When you see `Password:` → type your **Mac login password** (the one you use to unlock the machine / install apps). **Nothing shows as you type** — just type it and press Enter. If it says `Press RETURN to continue`, press Enter.

**On Windows**
> ⚠️ This kit runs on **WSL (Ubuntu)** — **not** native PowerShell/CMD (no bash/apt there). On Windows, install WSL first and do every step inside Ubuntu.
- Claude Code runs under **WSL (Ubuntu)**. Open **Start** → type `Ubuntu` (or `WSL`) → Enter. *(No WSL yet? Right-click **PowerShell** → "Run as administrator" → run `wsl --install` → reboot, and set an Ubuntu username + password when prompted.)*
- **Paste** the Linux command (e.g. `sudo apt-get update && sudo apt-get install -y nodejs npm python3`) → Enter. *(Paste in a Windows terminal: right-click, or `Ctrl + Shift + V`.)*
- When you see `[sudo] password for <name>:` → type your **Ubuntu/WSL user password** (the one you set the first time you opened Ubuntu) — **NOT** your Windows login password. It's invisible as you type too.
- Windows has **no Homebrew** — everything is installed inside Ubuntu with `apt` as above.

> Mac or Windows: this password goes **straight into the Terminal**, never into the chat with Claude.

</details>

---

<a id="tech"></a>
## 6. Technical details

You don't need this part to use the kit.

### How it keeps you logged in

Each time Claude Code starts, a check runs in the background. It never opens a browser by itself:

```mermaid
flowchart TD
    A["Claude Code starts"] --> B{"Token still valid?<br/>(about 2 hours)"}
    B -- "Yes" --> OK["Ready to use"]
    B -- "No" --> C{"Refresh token still valid?<br/>(about 7 days since last renewal)"}
    C -- "Yes" --> D["Renews by itself"] --> OK
    C -- "No" --> E["You log in once more"] --> OK
```

For renewal to work, the app must have **Refresh user_access_token** turned on in Security Settings, with a new version published after that.

### What the kit contains

| Part | What it does |
|------|--------------|
| `install.sh` | Installs Node.js ≥ 18 and python3 if missing, installs `@larksuite/cli`, copies the skill and scripts, adds 2 `SessionStart` hooks to `~/.claude/settings.json` |
| `skills/lark-cli-setup/SKILL.md` | The guide Claude follows to walk you through setup and login |
| `lark-cli-ensure-auth` | Renews your login |
| `lark-cli-check-update` | Checks for a new CLI version, every 30 days by default |
| `uninstall.sh` | Removes the kit, keeps your Lark login |

The App Secret and tokens are encrypted and stored on your computer. The App Secret is a password: never post it publicly or commit it to Git.

### Install by command

```bash
curl -fsSL https://raw.githubusercontent.com/nixthinh-bit/lark-cli-onboarding/main/install.sh | bash
lark-cli config init --new --brand lark   # creates an app in the browser (Feishu: --brand feishu)
lark-cli auth login --recommend           # asks for every area (narrower: --domain calendar,docs)
lark-cli calendar +agenda --as user       # try it: today's agenda
```

### Updating

- `npm i -g @larksuite/cli@latest`: updates the CLI only.
- `lark-cli update`: updates the CLI and the official skill pack, and installs the pack if you don't have it.

| Environment variable | Default | Effect |
|----------------------|---------|--------|
| `LARK_CLI_AUTO_UPDATE` | `0` | Set `1` to install new versions automatically instead of only being told |
| `LARK_CLI_UPDATE_INTERVAL_DAYS` | `30` | Days between checks |

### Lark's official skill pack

```bash
npx skills add larksuite/cli -g -y   # installs about 25 skills, then restart Claude Code
npx skills ls -g                     # see what's installed
```

### Contributing

Issues and PRs are welcome. Never commit App Secrets, tokens or internal paths. Check syntax after editing:

```bash
for f in install.sh uninstall.sh skills/lark-cli-setup/scripts/*; do bash -n "$f"; done
```

## License

[MIT](./LICENSE) © 2026 nixthinh-bit
