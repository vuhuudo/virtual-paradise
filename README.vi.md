# Virtual☆Paradise — Hướng dẫn nhanh (Tiếng Việt)

[English](README.md) • **Tiếng Việt**

Desktop của chính Omarchy, khoác màu neon Miku: thanh bar gồm ba đảo nổi,
wallpaper Miku động, màn hình đăng nhập greetd theo bảng màu của theme, và cùng
một lớp kính với viền gradient trên mọi bề mặt.

## Cài đặt

Yêu cầu: **Omarchy 4.6 trở lên** (Arch Linux, Hyprland cấu hình Lua, greetd).
Bản 1.11.x là bản cuối hỗ trợ Omarchy 4.5.

```bash
git clone https://github.com/vuhuudo/virtual-paradise.git
cd virtual-paradise
./install.sh
```

| Lệnh | Việc làm |
|---|---|
| `./install.sh` | Cài đầy đủ (sudo cho gói, driver quạt và màu splash đăng nhập) |
| `./install.sh --user-only` | Chỉ cài trong home, không cần sudo |
| `./install.sh --no-boot` | Bỏ qua màu splash đăng nhập |
| `./install.sh --boot-only` | Chỉ áp lại màu splash greetd |
| `./install.sh --no-autologin` | Hiện màn hình đăng nhập thay vì tự đăng nhập |
| `./install.sh --force-shell-layout` | Ghi đè `shell.json` đã tuỳ biến bằng layout của theme |
| `./install.sh --no-agent` / `--agent-only` | Bỏ qua / chỉ cài Claude Code và các skill |
| `./install.sh diagnose` | Báo cáo chẩn đoán, không ghi gì |

Installer **idempotent**: chạy lại bao nhiêu lần cũng hội tụ về cùng một trạng
thái. `~/.zshrc` bạn đã sửa được giữ nguyên, uninstall không xoá wallpaper bạn
tự thêm. Theme không clone plugin nào từ repo khác: widget trên bar là của
Omarchy, còn plugin riêng của theme nằm ngay trong repo này.

**Nâng cấp từ 2.x**: chạy `./install.sh`. Installer gỡ đúng những gì bản 2.x đã
cài (11 plugin bên ngoài, 10 widget fork, lớp override, bộ cập nhật plugin,
watchdog âm thanh, hook post-update), và bật lại các plugin gốc mà 2.x đã tắt,
trong đó có màn hình khoá của Omarchy. Plugin bạn tự thêm, hoặc plugin gốc bạn
tự tắt, được giữ nguyên. Bar cũ trong `/usr/share/omarchy/shell/plugins/` bị gỡ
khi có sudo; với `--user-only`, installer in ra lệnh để bạn tự gỡ. Máy đang ở
1.x thì cài 2.x trước.

## Tính năng chính

- **Gradient**: **cyan → xanh lá → hồng → magenta**, giữa mỗi cặp là màu cầu
  nối lấy theo điểm giữa OKLCH (aqua `#14febc`, mơ `#ffa85e`, orchid `#ff43f3`)
  nên chuyển màu mượt, không bị xám đục như khi trộn RGB giữa xanh lá và hồng.
  Khai báo một lần (`gradient` trong `theme/colors.toml`) và dùng chung cho viền
  cửa sổ, đảo bar, popup, menu, màn khoá, Cava, logo fastfetch, Matrix và
  banner; mỗi palette
  trong Paradise Tools có cầu nối tính từ chính màu của nó.
- **Paradise bar**: bar của chính Omarchy 4.6, vẽ thành ba đảo nổi. Mỗi đảo là
  bề mặt popup của theme (kính tối, viền gradient trong `theme/shell.toml`),
  nên bar, popup, menu, thông báo và màn hình khoá cùng một
  kiểu. Viền đảo xoay cùng nhịp với viền cửa sổ (3 giây một vòng); menu
  `SUPER + SPACE`, lưới ứng dụng `SUPER + ALT + SPACE`, popup và màn khoá cũng
  xoay khi đang mở. Bar là plugin
  người dùng (`~/.config/omarchy/plugins/<user>.paradise-bar`), không cần sudo.
- **Widget**: menu, workspace, cửa sổ đang mở, Cava (12 cột theo gradient, ngủ
  khi im lặng), media, thời tiết, đồng hồ, nhiệt độ CPU (bấm để bật/tắt Cooler
  Boost, icon quạt quay khi đang bật), indicator, cập nhật, tray, bàn phím,
  micro, Bluetooth, âm thanh, mạng, pin, và **Paradise Tools**. Mọi widget, trừ
  Cava, nhiệt độ CPU và Tools, là của Omarchy nên tự theo các bản cập nhật.
- **Paradise Tools** (nút bảng màu cuối bar): chỉnh 8 vai trò màu, bảng màu, nhập
  hex, Undo/Redo/Reset, cảnh báo và sửa độ tương phản, phối màu từ một màu gốc,
  lấy màu từ wallpaper hoặc ảnh, xem trước cho người mù màu; các palette có sẵn
  (Default, Catppuccin, Tokyo Night, Gruvbox, Nord, Everforest, Kanagawa,
  Rosé Pine, Hackerman, Dracula, Mono); lưu/tải/nhập/xuất theme; tint wallpaper.
- **Hiệu ứng**: glitch khi đóng cửa sổ (`SUPER + Q` / `SUPER + W`), viền đỏ rung
  khi lệnh terminal lỗi, edge glow khi đổi workspace hoặc có thông báo, hex
  spotlight trong terminal, màn glitch khi đăng nhập/đăng xuất, âm thanh UI.
- **Wallpaper động**: `Miku_hatsune.mp4` bản gốc 2560×1438 60fps, do engine nền
  của Omarchy phát.
- **Đăng nhập/khởi động**: màn hình greetd, splash khởi động và màn hình tắt máy
  của Omarchy lấy màu từ các key `splash_*` trong `colors.toml`.
- **Menu Omarchy** (`SUPER + SPACE`): mục **Virtual☆Paradise** gồm rice layout,
  Matrix, Cooler Boost, đăng xuất/khởi động lại/tắt máy kèm màn glitch.

## Phím tắt nhanh

| Phím | Việc |
|---|---|
| `SUPER + ALT + Q` | Rice layout (fastfetch, btop, momoisay, Cava, Matrix) |
| `SUPER + ALT + C` | Bật/tắt Cooler Boost |
| `SUPER + Q` / `SUPER + W` | Đóng cửa sổ kiểu glitch death |
| `SUPER + R` | Chế độ resize (H/J/K/L hoặc mũi tên, ESC/RETURN để thoát) |
| `SUPER + SHIFT + R` | Reload Hyprland |
| `SUPER + backslash` | Screensaver của Omarchy |
| `SUPER + SPACE` | Menu Omarchy (có mục Virtual☆Paradise) |

Xem đầy đủ trong [KEYBINDINGS.md](KEYBINDINGS.md).

## shell.json của bạn

Theme chỉ ghi layout bar khi `shell.json` vẫn là layout của theme: chưa có file,
đang là layout mặc định của Omarchy, hoặc là layout theme áp lần trước (layout
của 2.x cũng tính). Khi bạn đã tự sửa bar, installer và hook giữ nguyên layout
đó; muốn ghi đè thì dùng `./install.sh --force-shell-layout`. Trong mọi trường
hợp, theme thêm ba overlay của nó vào `plugins` khi đang dùng theme và gỡ chúng
ra khi bạn đổi sang theme khác.

## Claude Code và agent skill

Installer cài Claude Code (gói `claude-code` của Omarchy) cùng một bộ skill gọn
(khoảng 1.500 token mỗi phiên): **Ponytail**, **insecure-defaults** và
**sharp-edges** (Trail of Bits), **qt-qml / qt-qml-review / qt-qml-profiler**
cùng MCP `qt-docs`, và **Agent Reach**. Danh sách nằm trong `lib/step-agent.sh`;
sửa xong chạy `./install.sh --agent-only`. Uninstaller để nguyên Claude Code và
skill của bạn.

## Gỡ cài đặt

```bash
./uninstall.sh        # hoặc: uninstall-virtual-paradise
```

Chuyển sang theme gốc, gỡ file, plugin, hook, timer và các dòng menu của theme
(kể cả những gì 2.x để lại), khôi phục cấu hình gốc của bạn, trả lại
`shell.json` mặc định nếu bạn chưa tuỳ biến (nếu đã tuỳ biến thì chỉ gỡ overlay
của theme), và giữ một bản snapshot trong
`~/.local/state/virtual-paradise/uninstall-backup-<thời điểm>/`.

## Phát triển

```bash
./tests/run.sh             # toàn bộ test
./tests/run.sh tc2 tc18    # một vài test case
```

Bộ test chạy trong HOME sandbox, mọi lệnh có thể chạm tới phiên đang chạy đều
được shim. Khi Omarchy cập nhật bar gốc, `tools/check-upstream-drift.py` sẽ báo:
chép `Bar.qml` và `BarModel.js` mới vào `plugins/paradise-bar/`, áp lại các dòng
đánh dấu `VP:`, chạy test rồi ghi nhận bằng `--update`.
