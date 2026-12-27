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

| Mảng | Claude làm giúp | Bạn có thể nói |
|------|-----------------|----------------|
| 📅 Lịch và họp | Xem, đặt lịch, tìm giờ trống, đặt phòng, tóm tắt biên bản họp | *"Tuần này tôi họp gì? Tóm tắt các cuộc họp hôm qua."* |
| 📧 Mail và tin nhắn | Đọc, tìm, soạn, trả lời mail; tìm và gửi tin nhắn; tra danh bạ | *"Tóm tắt các mail chưa đọc."* |
| 📄 Tài liệu và file | Tạo, sửa tài liệu, wiki, slide, bảng vẽ; sắp xếp file trên Drive | *"Tạo tài liệu 'Kế hoạch tuần' với 3 gạch đầu dòng."* |
| 📊 Dữ liệu | Tạo bảng, thêm và sửa dữ liệu, công thức, biểu đồ, dashboard | *"Thêm một khách hàng mới vào Base này."* |
| ✅ Công việc | Quản lý task, OKR, đơn phê duyệt, xem chấm công của bạn | *"Task nào của tôi sắp đến hạn?"* |
| 🧩 Mở rộng | Làm trang web và ứng dụng nhỏ, tự tạo kỹ năng mới | *"Làm một trang giới thiệu sự kiện từ tài liệu này."* |

Các mảng này đến từ **25 kỹ năng (skill) chính thức của Lark**. Skill là bản hướng dẫn để Claude biết dùng từng phần của Lark cho đúng. Lúc cài, Claude sẽ hỏi bạn có muốn thêm bộ này không, nên chọn **có**.

<details>
<summary>📋 Xem đủ 25 skill (bấm để mở)</summary>

| Skill | Dùng để |
|-------|---------|
| **Lịch và họp** | |
| `lark-calendar` | Xem, tạo, sửa lịch; tìm giờ trống; đặt phòng họp |
| `lark-meeting` | Tra cuộc họp, biên bản, lời thoại và Minutes |
| `lark-note` | Ghi chú họp (nay đã gộp vào `lark-meeting`) |
| `lark-workflow-meeting-summary` | Gom biên bản nhiều cuộc họp thành một báo cáo |
| `lark-workflow-standup-report` | Tóm tắt lịch và việc chưa xong trong ngày |
| **Mail và tin nhắn** | |
| `lark-mail` | Đọc, tìm, soạn, gửi, chuyển tiếp mail |
| `lark-im` | Gửi, trả lời, tìm tin nhắn; quản lý nhóm chat |
| `lark-contact` | Tìm người theo tên hoặc email |
| `lark-event` | Theo dõi sự kiện mới, ví dụ có tin nhắn đến |
| **Tài liệu và file** | |
| `lark-doc` | Đọc, tạo, sửa tài liệu |
| `lark-wiki` | Quản lý không gian và trang wiki |
| `lark-drive` | Tải lên, tải xuống, sắp xếp file; quyền và bình luận |
| `lark-markdown` | Tạo, sửa file Markdown trên Drive |
| `lark-slides` | Tạo và sửa slide |
| `lark-whiteboard` | Xem và sửa bảng vẽ |
| **Dữ liệu** | |
| `lark-base` | Bảng, bản ghi, view, công thức, dashboard, form, workflow |
| `lark-sheets` | Bảng tính: ô, công thức, biểu đồ, pivot, nhập xuất Excel |
| **Công việc** | |
| `lark-task` | Tạo, giao, theo dõi task |
| `lark-okr` | Xem và cập nhật OKR |
| `lark-approval` | Xem, duyệt, từ chối, gửi đơn phê duyệt |
| `lark-attendance` | Xem lịch sử chấm công của bạn |
| **Mở rộng và nền tảng** | |
| `lark-apps` | Làm và đăng trang web, ứng dụng nhỏ (Miaoda/Spark) |
| `lark-openapi-explorer` | Tìm tính năng Lark chưa có sẵn trong các skill khác |
| `lark-skill-maker` | Tự tạo skill mới cho việc hay lặp lại |
| `lark-shared` | Đăng nhập, phân quyền và quy tắc an toàn chung |

Danh sách theo bản CLI 1.0.102. Dùng được phần nào còn tuỳ gói Lark và quyền của bạn trong công ty.

</details>

Claude dùng quyền của chính bạn, nên chỉ thấy những gì bạn thấy được trên Lark. Claude có thể làm sai: hãy đọc kỹ trước khi đồng ý cho nó gửi, sửa hoặc xoá.

---

<a id="chuan-bi"></a>
## 3. Cần chuẩn bị gì?

- [ ] **Tài khoản Claude trả phí** (Pro trở lên) để dùng Claude Code (chưa cài thì xem [Bước 2](#cach-cai))
- [ ] **Tài khoản Lark hoặc Feishu** đang dùng được
- [ ] **Máy Mac, Linux, hoặc Windows có WSL** ([xem Bước 1](#cach-cai))
- [ ] *(Nên có)* **Điện thoại đã đăng nhập Lark** để quét mã QR

**Có cần hỏi admin không?** Thường là không. Bạn cần admin khi công ty chặn tự tạo app, yêu cầu duyệt app, hoặc team đã có app dùng chung. Rơi vào trường hợp nào, Claude sẽ báo và chỉ bạn cần xin gì.

---

<a id="cach-cai"></a>
## 4. Cách cài

```mermaid
flowchart LR
    S1["1. Mở Terminal"] --> S2["2. Mở Claude Code<br/>gõ claude"]
    S2 --> S3["3. Dán một câu<br/>nhấn Enter"]
    S3 --> S4["4. Đồng ý<br/>khi được hỏi"]
    S4 --> S5["5. Duyệt trên Lark<br/>link hoặc mã QR"]
    S5 --> S6["6. Khởi động lại<br/>và dùng thử"]
```

### Bước 1. Mở Terminal

Terminal là cửa sổ để gõ lệnh. Mac có sẵn, còn Windows cần cài thêm Ubuntu một lần.

| | 🍎 Mac | 🪟 Windows |
|---|--------|------------|
| **Mở** | Nhấn `Cmd ⌘` + `Space`, gõ `Terminal`, nhấn `Enter` | Nhấn phím `Windows`, gõ `Ubuntu`, nhấn `Enter` |
| **Dán lệnh** | `Cmd ⌘` + `V` | `Ctrl` + `Shift` + `V`, hoặc bấm chuột phải |
| **Chạy lệnh** | `Enter` | `Enter` |

<details>
<summary>🪟 Windows chưa có Ubuntu? Cài một lần như sau</summary>

1. Nhấn phím `Windows`, gõ `PowerShell`. Bấm chuột phải vào **Windows PowerShell**, chọn **Run as administrator**.
2. Dán lệnh này rồi nhấn `Enter`:
   ```powershell
   wsl --install
   ```
3. Khởi động lại máy.
4. Nhấn phím `Windows`, gõ `Ubuntu`, nhấn `Enter`. Đặt tên và mật khẩu khi được hỏi, rồi nhớ mật khẩu này.

Cần Windows 11, hoặc Windows 10 bản 2004 trở lên. Từ đây, mọi lệnh đều dán vào cửa sổ **Ubuntu**, không phải PowerShell.

</details>

### Bước 2. Mở Claude Code

Trong cửa sổ vừa mở, gõ lệnh này rồi nhấn `Enter`:

```bash
claude
```

Máy báo `command not found`? Tức là chưa cài. Dán lệnh dưới đây, nhấn `Enter`, chờ đến khi hiện "successfully installed", mở cửa sổ mới rồi gõ lại `claude`:

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

Lần đầu mở, trình duyệt sẽ hiện ra để bạn đăng nhập tài khoản Claude.

### Bước 3. Dán câu này vào Claude Code

```
Pull repo https://github.com/nixthinh-bit/lark-cli-onboarding giúp tôi, rồi kết nối lark-cli theo hướng dẫn trong đó.
```

Nhấn `Enter`. Claude tự tải và cài những thứ còn thiếu.

### Bước 4. Đồng ý khi Claude hỏi

Claude xin phép trước khi chạy lệnh. Đọc qua, dùng phím mũi tên chọn **Yes** rồi nhấn `Enter`. Các lệnh cài đặt ở đây không xoá dữ liệu và không tốn tiền.

### Bước 5. Duyệt trên Lark

Claude đưa link và mã QR. Mở link hoặc quét bằng điện thoại, bấm đồng ý, rồi quay lại nhắn Claude *"xong rồi"*. Thường có hai lần duyệt: một lần tạo app, một lần đăng nhập.

Mặc định Claude xin quyền cho mọi mảng của Lark. Muốn hẹp hơn, hãy nói trước, ví dụ *"chỉ xin quyền lịch và tài liệu"*.

### Bước 6. Khởi động lại và dùng thử

Gõ `exit`, nhấn `Enter`, rồi gõ lại `claude`. Thử hỏi: *"Hôm nay tôi có lịch gì?"*

<a id="app-id"></a>
### Khi nào phải tự lấy App ID?

**Thường là không cần**, vì ở Bước 5 Claude đã tạo app cho bạn. Chỉ làm phần này khi công ty không cho tự tạo app theo cách đó, hoặc team đã có app dùng chung.

```mermaid
flowchart LR
    A["Trang app của Lark<br/>trên trình duyệt"] -- "copy App ID<br/>và App Secret" --> B["Cửa sổ Terminal<br/>lệnh lark-cli config init"]
    B --> C["Quay lại Claude Code<br/>nhắn: tôi nhập xong rồi"]
```

**Lấy hai mã trên trình duyệt**

1. Mở trang app: [Lark quốc tế](https://open.larksuite.com/app) hoặc [Feishu](https://open.feishu.cn/app), rồi đăng nhập.
2. Bấm vào app của team. Chưa có thì bấm **Create custom app**, đặt tên rồi tạo.
3. Ở menu trái, mở **Credentials & Basic Info**. Bạn sẽ thấy:
   - **App ID**: bắt đầu bằng `cli_`
   - **App Secret**: bấm biểu tượng con mắt để hiện. Đây là mật khẩu, đừng gửi cho ai.

Không thấy app hoặc không mở được trang này? Nhờ admin Lark của công ty gửi hai mã cho bạn.

**Nhập vào Terminal**

1. Mở thêm **một cửa sổ Terminal mới** như Bước 1 (đừng gõ vào khung chat với Claude).
2. Dán lệnh này rồi nhấn `Enter`:
   ```bash
   lark-cli config init
   ```
3. Làm theo từng màn hình, dùng phím mũi tên `↑` `↓` để chọn:

   | Màn hình hiện | Bạn làm |
   |---------------|---------|
   | `Language / 语言` | Chọn **English**, `Enter` |
   | `Select action` | Chọn **Enter app credentials yourself**, `Enter` |
   | `App ID` | Dán App ID, `Enter` |
   | `App Secret` | Dán App Secret (chỉ hiện dấu `*`), `Enter` |
   | `Platform` | Chọn **Lark** hoặc **Feishu**, `Enter` |

4. Thấy `App configured!` là xong. Quay lại Claude Code, nhắn: *"Tôi nhập App ID xong rồi, làm tiếp bước đăng nhập giúp tôi."*

<a id="mat-khau"></a>
### 🔐 Máy hỏi mật khẩu thì gõ gì?

| Bạn thấy | Gõ mật khẩu nào |
|----------|-----------------|
| Mac: `Password:` | Mật khẩu mở máy Mac |
| Ubuntu trên Windows: `[sudo] password for …` | Mật khẩu Ubuntu bạn đặt ở Bước 1, không phải mật khẩu Windows |

Gõ trong cửa sổ Terminal, đừng gõ vào khung chat với Claude. Lúc gõ màn hình không hiện gì, đó là bình thường: cứ gõ xong rồi nhấn `Enter`.

---

<a id="truc-trac"></a>
## 5. Gặp trục trặc?

| Bạn thấy | Hãy làm |
|----------|---------|
| Lark đòi đăng nhập lại sau hơn một tuần không dùng | Bình thường. Nói *"Đăng nhập Lark bằng QR"* |
| Cứ khoảng 2 giờ lại phải đăng nhập | Nói với Claude: *"Kiểm tra vì sao Lark không tự gia hạn đăng nhập"*. Thường là app thiếu một cài đặt, Claude sẽ chỉ chỗ bật |
| Báo thiếu quyền | Gửi thông báo đó cho Claude. Có thể cần admin duyệt |
| Máy Mac báo chưa có Homebrew | Mở [brew.sh](https://brew.sh), copy lệnh ở ô **Install Homebrew**, dán vào một cửa sổ Terminal mới, nhấn `Enter` và [nhập mật khẩu Mac](#mat-khau). Xong thì nói Claude làm tiếp |
| Claude hỏi App ID và App Secret | Xem [cách lấy App ID](#app-id) |
| Muốn gỡ | Nói *"Gỡ lark-cli-onboarding giúp tôi"* |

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
