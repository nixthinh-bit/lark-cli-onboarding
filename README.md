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

| Area | What Claude does for you | You can say |
|------|--------------------------|-------------|
| 📅 Calendar and meetings | View and book events, find free time, book rooms, summarize meeting notes | *"What meetings do I have this week? Summarize yesterday's."* |
| 📧 Mail and messages | Read, search, draft and reply to mail; find and send messages; look people up | *"Summarize my unread emails."* |
| 📄 Docs and files | Create and edit docs, wikis, slides, whiteboards; organize Drive files | *"Create a doc called 'Weekly Plan' with 3 bullet points."* |
| 📊 Data | Build tables, add and edit data, formulas, charts, dashboards | *"Add a new customer to this Base."* |
| ✅ Work tracking | Manage tasks, OKRs and approvals; view your attendance | *"Which of my tasks are due soon?"* |
| 🧩 Extras | Build small web pages and apps, create new skills | *"Make an event page from this doc."* |

These come from **Lark's 25 official skills**. A skill is a guide that teaches Claude to use one part of Lark properly. During setup Claude asks whether to add them; we suggest **yes**.

<details>
<summary>📋 See all 25 skills (click to open)</summary>

| Skill | What it's for |
|-------|---------------|
| **Calendar and meetings** | |
| `lark-calendar` | View, create and edit events; find free time; book rooms |
| `lark-meeting` | Look up meetings, notes, transcripts and Minutes |
| `lark-note` | Meeting notes (now handled by `lark-meeting`) |
| `lark-workflow-meeting-summary` | Combine notes from several meetings into one report |
| `lark-workflow-standup-report` | Summarize the day's events and unfinished tasks |
| **Mail and messages** | |
| `lark-mail` | Read, search, draft, send and forward mail |
| `lark-im` | Send, reply to and search messages; manage group chats |
| `lark-contact` | Find people by name or email |
| `lark-event` | Watch for new events, such as incoming messages |
| **Docs and files** | |
| `lark-doc` | Read, create and edit docs |
| `lark-wiki` | Manage wiki spaces and pages |
| `lark-drive` | Upload, download and organize files; permissions and comments |
| `lark-markdown` | Create and edit Markdown files in Drive |
| `lark-slides` | Create and edit slides |
| `lark-whiteboard` | View and edit whiteboards |
| **Data** | |
| `lark-base` | Tables, records, views, formulas, dashboards, forms, workflows |
| `lark-sheets` | Spreadsheets: cells, formulas, charts, pivots, Excel import and export |
| **Work tracking** | |
| `lark-task` | Create, assign and track tasks |
| `lark-okr` | View and update OKRs |
| `lark-approval` | View, approve, reject and submit approvals |
| `lark-attendance` | View your own attendance records |
| **Extras and foundations** | |
| `lark-apps` | Build and publish web pages and small apps (Miaoda/Spark) |
| `lark-openapi-explorer` | Find Lark features the other skills don't cover |
| `lark-skill-maker` | Create new skills for work you repeat |
| `lark-shared` | Login, permissions and shared safety rules |

List as of CLI 1.0.102. What you can actually use also depends on your Lark plan and your permissions at work.

</details>

Claude uses your own permissions, so it only sees what you can see in Lark. It can make mistakes: read carefully before you let it send, change or delete anything.

---

<a id="need"></a>
## 3. What do you need?

- [ ] **A paid Claude account** (Pro or higher) to use Claude Code (not installed yet? See [Step 2](#install))
- [ ] **A working Lark or Feishu account**
- [ ] **A Mac, Linux, or Windows computer with WSL** ([see Step 1](#install))
- [ ] *(Recommended)* **Your phone signed in to Lark**, to scan a QR code

**Do you need an admin?** Usually not. You do if your company blocks self-made apps, requires app approval, or your team already shares an app. Claude tells you if that happens and what to ask for.

---

<a id="install"></a>
## 4. How to install

```mermaid
flowchart LR
    S1["1. Open Terminal"] --> S2["2. Open Claude Code<br/>type claude"]
    S2 --> S3["3. Paste one sentence<br/>press Enter"]
    S3 --> S4["4. Say yes<br/>when asked"]
    S4 --> S5["5. Approve in Lark<br/>link or QR code"]
    S5 --> S6["6. Restart<br/>and try it"]
```

### Step 1. Open Terminal

Terminal is a window for typing commands. Macs have it built in; Windows needs Ubuntu added once.

| | 🍎 Mac | 🪟 Windows |
|---|--------|------------|
| **Open it** | Press `Cmd ⌘` + `Space`, type `Terminal`, press `Enter` | Press the `Windows` key, type `Ubuntu`, press `Enter` |
| **Paste a command** | `Cmd ⌘` + `V` | `Ctrl` + `Shift` + `V`, or right-click |
| **Run it** | `Enter` | `Enter` |

<details>
<summary>🪟 No Ubuntu on Windows yet? Install it once</summary>

1. Press the `Windows` key and type `PowerShell`. Right-click **Windows PowerShell** and choose **Run as administrator**.
2. Paste this and press `Enter`:
   ```powershell
   wsl --install
   ```
3. Restart your computer.
4. Press the `Windows` key, type `Ubuntu`, press `Enter`. Choose a username and password when asked, and remember the password.

You need Windows 11, or Windows 10 version 2004 or later. From here on, paste every command into the **Ubuntu** window, not PowerShell.

</details>

### Step 2. Open Claude Code

In the window you just opened, type this and press `Enter`:

```bash
claude
```

Does it say `command not found`? Then it isn't installed yet. Paste the line below, press `Enter`, wait for "successfully installed", open a new window and type `claude` again:

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

The first time, a browser opens so you can sign in to your Claude account.

### Step 3. Paste this into Claude Code

```
Clone https://github.com/nixthinh-bit/lark-cli-onboarding for me, then connect lark-cli by following its instructions.
```

Press `Enter`. Claude downloads and installs whatever is missing.

### Step 4. Say yes when Claude asks

Claude asks before it runs a command. Read it, use the arrow keys to pick **Yes**, then press `Enter`. The setup commands here don't delete data or cost money.

### Step 5. Approve in Lark

Claude gives you a link and a QR code. Open the link or scan it with your phone, approve, then come back and tell Claude *"done"*. There are usually two approvals: one to create the app, one to log in.

By default Claude asks for access to every area of Lark. For less, say so first, for example *"only ask for calendar and docs"*.

### Step 6. Restart and try it

Type `exit`, press `Enter`, then type `claude` again. Try: *"What's on my calendar today?"*

<a id="app-id"></a>
### When do you need to get an App ID yourself?

**Usually you don't**, because Claude creates the app for you in Step 5. Do this only if your company doesn't allow apps to be created that way, or your team already shares one.

```mermaid
flowchart LR
    A["Lark's app page<br/>in your browser"] -- "copy App ID<br/>and App Secret" --> B["Terminal window<br/>lark-cli config init"]
    B --> C["Back in Claude Code<br/>say: I've entered it"]
```

**Get the two codes in your browser**

1. Open the app page: [Lark international](https://open.larksuite.com/app) or [Feishu](https://open.feishu.cn/app), and sign in.
2. Click your team's app. If there isn't one, click **Create custom app**, name it and create it.
3. In the left menu, open **Credentials & Basic Info**. You'll see:
   - **App ID**: starts with `cli_`
   - **App Secret**: click the eye icon to show it. This is a password; don't share it.

Can't see the app or open this page? Ask your company's Lark admin for the two codes.

**Enter them in Terminal**

1. Open **a new Terminal window** as in Step 1 (don't type these into the chat with Claude).
2. Paste this and press `Enter`:
   ```bash
   lark-cli config init
   ```
3. Follow the screens, using `↑` `↓` to choose:

   | Screen shows | What to do |
   |--------------|------------|
   | `Language / 语言` | Choose **English**, `Enter` |
   | `Select action` | Choose **Enter app credentials yourself**, `Enter` |
   | `App ID` | Paste the App ID, `Enter` |
   | `App Secret` | Paste the App Secret (shows only `*`), `Enter` |
   | `Platform` | Choose **Lark** or **Feishu**, `Enter` |

4. `App configured!` means it worked. Go back to Claude Code and say: *"I've entered the App ID, continue with the login."*

<a id="passwords"></a>
### 🔐 Which password does it want?

| You see | Type |
|---------|------|
| Mac: `Password:` | The password you unlock your Mac with |
| Ubuntu on Windows: `[sudo] password for …` | The Ubuntu password you chose in Step 1, not your Windows password |

Type it in the Terminal window, never in the chat with Claude. Nothing shows as you type; that's normal. Just finish and press `Enter`.

---

<a id="help"></a>
## 5. If something goes wrong

| You see | Do this |
|---------|---------|
| Lark asks you to log in after more than a week away | That's normal. Say *"Log in to Lark with a QR code"* |
| You have to log in about every 2 hours | Tell Claude: *"Check why Lark isn't renewing my login"*. Usually the app is missing a setting, and Claude shows you where to turn it on |
| A missing-permission message | Send the message to Claude. An admin may need to approve it |
| Your Mac says Homebrew is missing | Open [brew.sh](https://brew.sh), copy the command under **Install Homebrew**, paste it into a new Terminal window, press `Enter` and [type your Mac password](#passwords). Then tell Claude to continue |
| Claude asks for an App ID and App Secret | See [how to get an App ID](#app-id) |
| You want to remove it | Say *"Uninstall lark-cli-onboarding for me"* |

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
