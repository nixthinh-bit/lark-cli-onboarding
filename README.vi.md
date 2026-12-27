# Kết nối Claude với Lark

[English](./README.md) | **Tiếng Việt**

> Nói với Claude bằng câu bình thường, Claude làm việc trên Lark/Feishu giúp bạn. Không cần biết lập trình.

![status](https://img.shields.io/badge/status-active-brightgreen)
![platform](https://img.shields.io/badge/platform-macOS%20%7C%20Linux%20%7C%20Windows%20(WSL)-blue)
![license](https://img.shields.io/badge/license-MIT-yellow)

**Mục lục:** [Vì sao nên kết nối](#vi-sao) · [Làm được gì](#lam-duoc-gi) · [Cần chuẩn bị](#chuan-bi) · [Cách cài](#cach-cai) · [Gặp trục trặc](#truc-trac) · [Phần kỹ thuật](#ky-thuat)

---

<a id="vi-sao"></a>
## 1. Vì sao nên kết nối?

Bình thường, muốn Claude xử lý việc trên Lark, bạn phải mở Lark, copy nội dung, dán cho Claude, rồi copy kết quả ngược lại. Kết nối xong, Claude tự đọc và ghi trên Lark, còn bạn chỉ cần nói mình muốn gì.

```mermaid
flowchart LR
    A["Bạn<br/>nói điều mình cần"] --> B["Claude Code<br/>hiểu và lên các bước"]
    B --> C["Lark CLI<br/>cầu nối chính thức của Lark"]
    C --> D["Lark của bạn<br/>mail, lịch, tài liệu, Base"]
    D -. "kết quả" .-> A
```

**CLI là gì?** Là một chương trình nhỏ do chính Lark làm ra, nhận lệnh bằng chữ thay cho bấm chuột. Claude gõ lệnh thay bạn, nên bạn không phải học lệnh nào.

**Bộ cài này thêm gì?** Nó cài mọi thứ cần thiết, dẫn bạn đăng nhập, và giữ kết nối để bạn không phải đăng nhập lại mỗi 2 giờ.

---

<a id="lam-duoc-gi"></a>
## 2. Kết nối xong thì làm được gì?

| Mảng | Bạn có thể nói |
|------|----------------|
| 📅 Lịch | *"Hôm nay tôi có lịch gì?"* |
| 📧 Mail | *"Tóm tắt các mail chưa đọc."* |
| 📄 Tài liệu | *"Tạo tài liệu 'Kế hoạch tuần' với 3 gạch đầu dòng."* |
| 📊 Base | *"Thêm một dòng khách hàng mới vào Base này."* |
| ✅ Task | *"Liệt kê các task của tôi sắp đến hạn."* |
| 💬 Tin nhắn | *"Soạn tin nhắc họp gửi nhóm dự án, cho tôi xem trước."* |

Claude dùng quyền của chính bạn, nên chỉ thấy những gì bạn thấy được trên Lark. Claude có thể làm sai: hãy đọc kỹ trước khi đồng ý cho nó gửi, sửa hoặc xoá.

---

<a id="chuan-bi"></a>
## 3. Cần chuẩn bị gì?

- [ ] **Tài khoản Claude trả phí** (Pro trở lên) và **đã cài Claude Code**: [cài tại đây](https://claude.com/claude-code)
- [ ] **Tài khoản Lark hoặc Feishu** đang dùng được
- [ ] **Máy Mac, Linux, hoặc Windows có WSL** ([Windows làm thế nào?](#terminal))
- [ ] *(Nên có)* **Điện thoại đã đăng nhập Lark** để quét mã QR

**Có cần hỏi admin không?** Thường là không. Bạn cần admin khi công ty chặn tự tạo app, yêu cầu duyệt app, hoặc team đã có app dùng chung. Rơi vào trường hợp nào, Claude sẽ báo và chỉ bạn cần xin gì.

---

<a id="cach-cai"></a>
## 4. Cách cài

```mermaid
flowchart LR
    S1["1. Dán một câu<br/>vào Claude Code"] --> S2["2. Bấm cho phép<br/>khi được hỏi"]
    S2 --> S3["3. Duyệt trên Lark<br/>bấm link hoặc quét QR"]
    S3 --> S4["4. Khởi động lại<br/>Claude Code"]
```

**Bước 1.** Mở Claude Code, dán câu này rồi nhấn Enter:

```
Pull repo https://github.com/nixthinh-bit/lark-cli-onboarding giúp tôi, rồi kết nối lark-cli theo hướng dẫn trong đó.
```

**Bước 2.** Claude hỏi xin phép trước khi chạy lệnh. Đọc qua rồi bấm **Allow once** (Cho phép một lần). Các lệnh cài đặt ở đây không xoá dữ liệu và không tốn tiền.

**Bước 3.** Claude đưa link và mã QR. Bấm link hoặc quét bằng điện thoại, rồi bấm đồng ý trên Lark. Thường có hai lần duyệt: một lần tạo app, một lần đăng nhập. Mặc định Claude xin quyền cho mọi mảng của Lark; muốn hẹp hơn, hãy nói trước, ví dụ *"chỉ xin quyền lịch và tài liệu"*.

**Bước 4.** Khởi động lại Claude Code, rồi thử hỏi: *"Hôm nay tôi có lịch gì?"*

> **Nên cài thêm:** Claude sẽ hỏi bạn có muốn cài bộ kỹ năng chính thức của Lark không. Bộ này giúp Claude dùng Base, tài liệu, mail… thành thạo hơn. Nó áp dụng cho mọi dự án Claude Code trên máy, nên bạn quyết định.

> 🔐 **Mật khẩu:** nếu máy hỏi mật khẩu, hãy gõ trong cửa sổ Terminal của bạn, đừng gõ vào khung chat với Claude. Lúc gõ màn hình không hiện gì, đó là bình thường.

---

<a id="truc-trac"></a>
## 5. Gặp trục trặc?

| Bạn thấy | Hãy làm |
|----------|---------|
| Lark đòi đăng nhập lại sau hơn một tuần không dùng | Bình thường. Nói *"Đăng nhập Lark bằng QR"* |
| Cứ khoảng 2 giờ lại phải đăng nhập | Nói với Claude: *"Kiểm tra vì sao Lark không tự gia hạn đăng nhập"*. Thường là app thiếu một cài đặt, Claude sẽ chỉ chỗ bật |
| Báo thiếu quyền | Gửi thông báo đó cho Claude. Có thể cần admin duyệt |
| Máy Mac báo chưa có Homebrew | Vào [brew.sh](https://brew.sh), copy lệnh cài, dán vào Terminal, rồi nói Claude làm tiếp |
| Muốn gỡ | Nói *"Gỡ lark-cli-onboarding giúp tôi"* |

<a id="terminal"></a>
<details>
<summary>📖 Cách mở Terminal, dùng Windows và gõ mật khẩu nào (bấm để xem)</summary>

**Trên macOS**
1. Nhấn `Cmd (⌘)` + `Space` → gõ `Terminal` → Enter. (Hoặc: Finder → Applications → Utilities → Terminal.)
2. **Dán lệnh** được đưa (vd lệnh cài Homebrew copy từ [brew.sh](https://brew.sh)) bằng `Cmd + V` → Enter.
3. Khi thấy dòng `Password:` → gõ **mật khẩu đăng nhập máy Mac** (mật khẩu bạn dùng để mở máy / cài ứng dụng). **Gõ sẽ không hiện gì** — cứ gõ xong rồi Enter. Nếu nó nói `Press RETURN to continue` thì bấm Enter.

**Trên Windows**
> ⚠️ Bộ này chạy trên **WSL (Ubuntu)** — **không** chạy trên PowerShell/CMD thuần (không có bash/apt). Người dùng Windows hãy cài WSL trước rồi làm mọi bước bên trong Ubuntu.
- Claude Code chạy qua **WSL (Ubuntu)**. Mở **Start** → gõ `Ubuntu` (hoặc `WSL`) → Enter. *(Chưa có WSL? Mở **PowerShell** bằng chuột phải → "Run as administrator" → chạy `wsl --install` → khởi động lại máy, đặt username + mật khẩu cho Ubuntu khi được hỏi.)*
- **Dán lệnh** Linux (vd `sudo apt-get update && sudo apt-get install -y nodejs npm python3`) → Enter. *(Dán trong terminal Windows: chuột phải hoặc `Ctrl + Shift + V`.)*
- Khi thấy `[sudo] password for <tên>:` → gõ **mật khẩu người dùng Ubuntu/WSL** (cái bạn đặt lần đầu mở Ubuntu) — **KHÔNG phải** mật khẩu đăng nhập Windows. Gõ cũng không hiện chữ.
- Windows **không có Homebrew** — mọi thứ cài trong Ubuntu bằng `apt` như trên.

> Dù Mac hay Windows: mật khẩu này gõ **thẳng vào Terminal**, không bao giờ dán vào khung chat với Claude.

</details>

---

<a id="ky-thuat"></a>
## 6. Phần kỹ thuật

Không cần đọc phần này để sử dụng.

### Giữ đăng nhập như thế nào

Mỗi lần mở Claude Code, một đoạn kiểm tra chạy ngầm và không bao giờ tự mở trình duyệt:

```mermaid
flowchart TD
    A["Mở Claude Code"] --> B{"Token còn hạn?<br/>(khoảng 2 giờ)"}
    B -- "Còn" --> OK["Dùng được ngay"]
    B -- "Hết" --> C{"Refresh token còn hạn?<br/>(khoảng 7 ngày từ lần gia hạn cuối)"}
    C -- "Còn" --> D["Tự gia hạn"] --> OK
    C -- "Hết" --> E["Bạn đăng nhập lại một lần"] --> OK
```

Để tự gia hạn được, app phải bật **Refresh user_access_token** trong Security Settings và publish một phiên bản mới sau khi bật.

### Bộ cài làm những gì

| Thành phần | Việc nó làm |
|------------|-------------|
| `install.sh` | Cài Node.js ≥ 18 và python3 nếu thiếu, cài `@larksuite/cli`, chép skill và script, thêm 2 hook `SessionStart` vào `~/.claude/settings.json` |
| `skills/lark-cli-setup/SKILL.md` | Hướng dẫn để Claude dẫn bạn cài đặt và đăng nhập |
| `lark-cli-ensure-auth` | Tự gia hạn đăng nhập |
| `lark-cli-check-update` | Kiểm tra bản CLI mới, mặc định 30 ngày một lần |
| `uninstall.sh` | Gỡ bộ cài, giữ lại thông tin đăng nhập Lark |

App Secret và token được mã hoá và lưu trên máy bạn. App Secret là mật khẩu: đừng đăng lên chỗ công khai hay commit lên Git.

### Tự cài bằng lệnh

```bash
curl -fsSL https://raw.githubusercontent.com/nixthinh-bit/lark-cli-onboarding/main/install.sh | bash
lark-cli config init --new --brand lark   # tạo app qua trình duyệt (Feishu: --brand feishu)
lark-cli auth login --recommend           # xin quyền mọi mảng (hẹp hơn: --domain calendar,docs)
lark-cli calendar +agenda --as user       # thử: lịch hôm nay
```

### Cập nhật

- `npm i -g @larksuite/cli@latest`: chỉ cập nhật CLI.
- `lark-cli update`: cập nhật CLI và bộ kỹ năng chính thức. Chưa có bộ kỹ năng thì lệnh này sẽ cài luôn.

| Biến môi trường | Mặc định | Tác dụng |
|-----------------|----------|----------|
| `LARK_CLI_AUTO_UPDATE` | `0` | Đặt `1` để tự cài bản mới thay vì chỉ nhắc |
| `LARK_CLI_UPDATE_INTERVAL_DAYS` | `30` | Số ngày giữa hai lần kiểm tra |

### Bộ kỹ năng chính thức của Lark

```bash
npx skills add larksuite/cli -g -y   # cài khoảng 25 kỹ năng, rồi khởi động lại Claude Code
npx skills ls -g                     # xem đã cài gì
```

### Đóng góp

Hoan nghênh issue và PR. Đừng commit App Secret, token hay đường dẫn nội bộ. Kiểm tra cú pháp sau khi sửa:

```bash
for f in install.sh uninstall.sh skills/lark-cli-setup/scripts/*; do bash -n "$f"; done
```

## Giấy phép

[MIT](./LICENSE) © 2026 nixthinh-bit
