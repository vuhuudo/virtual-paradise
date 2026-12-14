# Virtual☆Paradise — Hướng dẫn nhanh (Tiếng Việt)

[English](README.md) • **Tiếng Việt**

Desktop của chính Omarchy khoác màu neon Miku: thanh bar gồm các đảo nổi,
wallpaper Miku động, và một gradient cyan → xanh lá → hồng → magenta xoay trên
mọi bề mặt.

## Tính năng

- **Gradient**: cyan → xanh lá → hồng → magenta. Giữa mỗi cặp là một màu cầu nối
  lấy theo điểm giữa OKLCH (aqua `#14febc`, mơ `#ffa85e`, orchid `#ff43f3`), nên
  chuyển màu mượt, không bị xám đục như khi trộn RGB giữa xanh lá và hồng.
  Gradient khai báo một lần (`gradient` trong `theme/colors.toml`) và dùng chung
  cho viền cửa sổ, đảo bar, popup, menu, màn khoá, Cava, logo fastfetch, Matrix
  và banner.
- **Paradise bar**: bar của chính Omarchy 4.6, vẽ thành ba đảo kính viền
  gradient. Viền đảo xoay cùng nhịp viền cửa sổ (3 giây một vòng). Menu
  `SUPER + SPACE`, lưới ứng dụng `SUPER + ALT + SPACE`, picker emoji và
  clipboard, polkit, popup của bar và màn khoá cũng xoay khi đang mở.
- **Widget**: mọi widget là của Omarchy, trừ ba widget của theme:
  - **Cava**: 12 cột theo gradient, không kèm tên bài hát, ngủ sau 2 giây im lặng;
  - **Nhiệt độ CPU**: bấm để bật/tắt Cooler Boost (icon quạt quay khi bật), vàng
    từ 70 °C, đỏ nhấp nháy từ 85 °C, chuột phải xem cảm biến;
  - **Vitals**: nút hình tim, bấm để xem tải CPU, GPU, bộ nhớ và ổ đĩa (vàng từ
    75 %, đỏ từ 90 %). Chỉ đo khi card đang mở, không đánh thức GPU NVIDIA đang ngủ.
- **Wallpaper động**: `Miku_hatsune.mp4` bản gốc 2560×1438 60fps, do engine nền
  của Omarchy phát. Wallpaper riêng đặt trong
  `~/.config/omarchy/backgrounds/virtual-paradise/`.
- **Hiệu ứng**: glitch khi đóng cửa sổ, viền đỏ rung khi lệnh terminal lỗi, edge
  glow, hex spotlight trong terminal, màn glitch trước khi đăng xuất/khởi động
  lại/tắt máy, âm thanh UI (`vp-sound.sh toggle` để tắt).
- **Terminal**: banner và logo fastfetch tô gradient theo từng ô; `ffa` là
  fastfetch với logo anime; `SUPER + ALT + Q` mở rice layout.
- **Palette**: `theme-switcher.sh list | default | catppuccin | custom <hex> |
  wallpaper | reset`. Mỗi palette có cầu nối gradient tính từ chính màu của nó.

## Cài đặt

Yêu cầu: **Omarchy 4.6 trở lên**. Cần sudo cho gói, driver quạt và màu splash
đăng nhập; `--user-only` cài phần còn lại mà không cần sudo.

```bash
git clone https://github.com/vuhuudo/virtual-paradise.git
cd virtual-paradise
./install.sh
```

| Lệnh | Việc làm |
|---|---|
| `./install.sh` | Cài đầy đủ |
| `./install.sh --user-only` | Chỉ cài trong home, không cần sudo |
| `./install.sh --no-boot` / `--boot-only` | Bỏ qua / chỉ áp lại màu splash đăng nhập |
| `./install.sh --no-autologin` | Hiện màn hình đăng nhập thay vì tự đăng nhập |
| `./install.sh --force-shell-layout` | Ghi đè `shell.json` đã tuỳ biến bằng layout của theme |
| `./install.sh --no-agent` / `--agent-only` | Bỏ qua / chỉ cài Claude Code và các skill |
| `./install.sh diagnose` | Báo cáo chẩn đoán, không ghi gì |

Installer **idempotent**: chạy lại bao nhiêu lần cũng được.

**Nâng cấp**: `git pull` rồi `./install.sh`. Installer gỡ đúng những gì bản cũ
đã cài:
- từ 3.0: Paradise Tools cùng các script của nó, và dòng intro lúc đăng nhập trong
  `autostart.lua`;
- từ 2.x: các plugin bên ngoài, widget fork, lớp override, bộ cập nhật plugin,
  watchdog âm thanh, hook post-update; đồng thời bật lại các plugin gốc mà 2.x đã
  tắt (trong đó có màn hình khoá của Omarchy).

Plugin bạn tự thêm, hoặc plugin gốc bạn tự tắt, được giữ nguyên.

## Phím tắt

| Phím | Việc |
|---|---|
| `SUPER + ALT + Q` | Rice layout |
| `SUPER + ALT + C` | Bật/tắt Cooler Boost |
| `SUPER + Q` / `SUPER + W` | Đóng cửa sổ kiểu glitch death |
| `SUPER + R` | Chế độ resize (H/J/K/L hoặc mũi tên, ESC/RETURN để thoát) |
| `SUPER + SHIFT + R` | Reload Hyprland |
| `SUPER + backslash` | Screensaver của Omarchy |
| `SUPER + SPACE` | Menu Omarchy (có mục Virtual☆Paradise) |

Xem đầy đủ trong [KEYBINDINGS.md](KEYBINDINGS.md).

## shell.json của bạn

Theme chỉ ghi layout bar khi `shell.json` vẫn là layout của theme: chưa có file,
đang là layout mặc định của Omarchy, layout theme đã áp lần trước, hoặc layout
của một bản cũ. Khi bạn đã tự sửa bar, layout của bạn được giữ nguyên;
`./install.sh --force-shell-layout` để ghi đè. Ba overlay của theme được thêm vào
`plugins` khi dùng theme và gỡ ra khi đổi sang theme khác.

## Các bản Omarchy sau này

Theme chỉ phụ thuộc vào Omarchy và được làm để phát hiện sớm khi Omarchy thay
đổi:
- **Bar gốc đổi:** installer cảnh báo khi `Bar.qml` của Omarchy khác bản mà
  Paradise bar được chép từ đó. Nếu một thay đổi làm bar không nạp được, Omarchy
  tự chuyển về bar gốc của nó, nên bạn không bao giờ mất bar.
- **Manifest plugin:** mọi plugin của theme được kiểm bằng `omarchy plugin
  validate` khi cài.
- **Xoay viền:** nếu Omarchy đổi cách hoạt động của `Color.shellValues`, bộ xoay
  tự dừng phần xoay các bề mặt khác, còn đảo bar vẫn xoay.

Sau khi cập nhật Omarchy, chạy `./install.sh` hoặc `./install.sh diagnose` để
xem có gì lệch. Cách cập nhật bar theo Omarchy nằm trong
[CONTRIBUTING.md](CONTRIBUTING.md).

## Claude Code và agent skill

Installer cài Claude Code (gói `claude-code` của Omarchy) cùng một bộ skill gọn,
khoảng 1.500 token mỗi phiên: **Ponytail**, **insecure-defaults** và
**sharp-edges**, các skill **Qt QML** kèm MCP `qt-docs`, và **Agent Reach**.
Danh sách nằm trong `lib/step-agent.sh`. Uninstaller để nguyên Claude Code và
skill của bạn.

## Gỡ cài đặt

```bash
./uninstall.sh        # hoặc: uninstall-virtual-paradise
```

Uninstaller:
- chuyển sang một theme gốc;
- gỡ file, plugin, hook, timer, script và các dòng menu của theme (kể cả những gì
  bản cũ để lại);
- khôi phục cấu hình gốc của bạn;
- trả lại `shell.json` mặc định nếu bạn chưa tuỳ biến;
- giữ một bản snapshot trong `~/.local/state/virtual-paradise/uninstall-backup-<thời điểm>/`.

Wallpaper bạn tự thêm được giữ nguyên.

## Phát triển

```bash
./tests/run.sh             # 26 test case, 415 kiểm tra
./tests/run.sh tc2 tc17    # một vài test case
```

Bộ test chạy trong HOME sandbox, mọi lệnh có thể chạm tới phiên đang chạy đều
được shim. Xem [CONTRIBUTING.md](CONTRIBUTING.md) và [CHANGELOG.md](CHANGELOG.md).
