# Virtual☆Paradise — Hướng dẫn nhanh (Tiếng Việt)

[English](README.md) • **Tiếng Việt**

Một theme neon cyberpunk cho **Omarchy 4.6 / Hyprland**: thanh island nổi, wallpaper động, màn hình đăng nhập greetd theo bảng màu Miku, cùng toàn bộ widget được phối lại theo màu Miku cyan.

## Cài đặt

Yêu cầu: **Omarchy 4.6 trở lên** (Arch Linux, Hyprland cấu hình Lua, greetd). Bản 1.11.x là bản cuối hỗ trợ Omarchy 4.5.

```bash
git clone https://github.com/vuhuudo/virtual-paradise.git
cd virtual-paradise
./install.sh
```

Các chế độ:

| Lệnh | Việc làm |
|---|---|
| `./install.sh` | Cài đầy đủ, gồm màu splash đăng nhập/khởi động (cần sudo) |
| `./install.sh --user-only` | Chỉ cài trong home, không cần sudo (island bar đã cài được giữ nguyên) |
| `./install.sh --no-boot` | Bỏ qua bước splash đăng nhập |
| `./install.sh --boot-only` | Chỉ làm mới màu splash greetd (cần sudo; `--sddm-only` là tên cũ) |
| `./install.sh --no-autologin` | Hiện màn hình đăng nhập greetd thay vì tự đăng nhập |
| `./install.sh --force-shell-layout` | Ghi đè `shell.json` đã tuỳ biến bằng layout của theme |
| `./install.sh --no-agent` | Bỏ qua Claude Code và các agent skill |
| `./install.sh --agent-only` | Chỉ cài/làm mới Claude Code và các agent skill |
| `./install.sh --hook` | Chỉ áp override + layout (cho script) |
| `./install.sh diagnose` | Xuất báo cáo chẩn đoán, không ghi gì |

Installer **idempotent**: chạy lại nhiều lần vẫn hội tụ, có backup và gỡ sạch được. `~/.zshrc` bạn đã sửa sau lần cài trước được giữ nguyên, và uninstall không xoá wallpaper bạn tự thêm. Khi nâng cấp từ 1.x, installer tự dọn: plugin đã nghỉ hưu (hyprmoncfg, notification bell), script cũ trong `~/.local/bin`, và theme SDDM/Plymouth mà bản 1.x cài trên Omarchy 4.5.

## Tính năng chính

- **Island bar**: 3 đảo nổi, hex underlay, comet stream, rim scanner, hover pill.
- **Widgets**: clock + lịch + world clock, weather (opt-in), vitals, CPU temp/Cooler Boost, micro, mạng, audio, pin, updates, tray, indicators, Tools.
- **Menu Tools**: X-Ray, OmaProton VPN, webcam, **Displays** (panel màn hình của Omarchy 4.6: scale, độ phân giải, tần số quét, sắp xếp), Projector & Cast, Bluetooth audio, và trang cài đặt (bánh răng).
- **Menu Omarchy** (`SUPER + SPACE`): thêm mục **Virtual☆Paradise** — rice layout, Matrix, Cooler Boost, cast màn hình, đăng xuất/khởi động lại/tắt máy kèm hiệu ứng glitch. Các dòng này nằm giữa hai comment đánh dấu trong `~/.config/omarchy/extensions/omarchy-menu.jsonc`, phần còn lại của file vẫn là của bạn.
- **Hiệu ứng**: viền gradient xoay, glitch death khi đóng cửa sổ, Matrix, hex spotlight, edge glow.
- **Wallpaper động**: một video duy nhất, `Miku_hatsune.mp4`, giữ nguyên bản gốc 2560×1438 60fps. Omarchy 4.6 tự phát video bằng engine nền của nó.
- **Đăng nhập/khởi động**: màn hình đăng nhập greetd, splash khởi động và màn hình tắt máy của Omarchy 4.6 lấy màu từ các key `splash_*` trong `colors.toml` — không cần rebuild initramfs, đổi biến thể màu thì splash cũng đổi theo.
- **An toàn**: override layer ghi lại file đã sửa, backup/restore, manifest chống xoá file người dùng, `shell.json` ghi atomic và chỉ ghi khi có thay đổi, khoá flock.
- **Cập nhật**: plugin pin/verify/rollback, hook sửa bar sau `omarchy update`.

## Claude Code và agent skill

Installer cài luôn Claude Code (gói `claude-code` của Omarchy, không hỏi mật
khẩu trên máy) cùng một bộ skill gọn, nên cài lại máy hay sang máy khác đều có
ngay môi trường code giống hệt. Mô tả của mọi skill được nạp vào mỗi phiên,
nên bộ này được giữ ở khoảng **1.500 token**:

- **Ponytail**: giải pháp gọn nhất, kèm `/ponytail-review`, `/ponytail-audit`.
- **insecure-defaults**, **sharp-edges** (Trail of Bits): soát cấu hình mặc định kém an toàn và API dễ dùng sai.
- **qt-qml**, **qt-qml-review**, **qt-qml-profiler** (Qt chính hãng) + agent review QML + MCP `qt-docs` tra tài liệu Qt 6.
- **Agent Reach**: đọc GitHub, YouTube, Bilibili, V2EX, web (không đăng nhập).

Plugin Qt đầy đủ có 14 skill (~2.800 token/phiên) và Claude Code không tắt được
từng skill trong plugin, nên installer chỉ lấy 3 skill QML từ một commit cố
định. Superpowers, static-analysis và second-opinion bị gỡ khi cài. Danh sách
nằm trong `lib/step-agent.sh`; sửa ở đó rồi chạy `./install.sh --agent-only`.
Uninstaller để nguyên Claude Code và skill của bạn.

## Phím tắt nhanh

| Phím | Việc |
|---|---|
| `SUPER + ALT + Q` | Rice layout (fastfetch, btop, momoisay, Cava, Matrix) |
| `SUPER + ALT + C` | Bật/tắt Cooler Boost |
| `SUPER + SHIFT + K` | Cast màn hình |
| `SUPER + Q` / `SUPER + W` | Đóng cửa sổ kiểu glitch death |
| `SUPER + R` | Chế độ resize (H/J/K/L hoặc mũi tên, ESC/RETURN để thoát) |
| `SUPER + SHIFT + R` | Reload config Hyprland |
| `SUPER + backslash` | Screensaver của Omarchy |
| `SUPER + SPACE` | Menu Omarchy (có mục Virtual☆Paradise) |
| `SUPER + CTRL + T` | Menu theme của Omarchy |

Xem đầy đủ trong [KEYBINDINGS.md](KEYBINDINGS.md).

## Cài đặt trong shell

Mở **Tools** trên thanh bar → biểu tượng **bánh răng**. Từ đây có thể:

- **Gap effects** mặc định bật; **Hover glow** và **Reduced motion** mặc định
  tắt (chỉnh trong `shell.json` nếu cần).
- **Custom theme**: 8 role — Accent, Secondary, Tertiary, Warm, Pink, Urgent,
  Background, Text. Chọn ô role rồi bấm một màu trên bảng màu trực quan (hoặc
  nhập hex). Mỗi lần bấm áp dụng ngay: `palette.json` được ghi qua
  `vp-palette.sh`, bar đổi màu ngay khi file watcher nhận thay đổi, không cần
  Apply và không restart shell. Có **Undo / Redo / Reset** (`Ctrl+Z`,
  `Ctrl+Shift+Z`), cảnh báo contrast Text/BG, và điều hướng bàn phím Tab + mũi
  tên + Enter. File theme được ghi trong lúc sửa, nhưng refresh toàn shell hoãn
  đến khi đóng panel để Undo/Redo còn dùng được. Có ô **seed** và nút
  Analogous/Complement/Triad để sinh role phụ, **From wallpaper** lấy palette
  từ background hiện tại, **From image** nhận đường dẫn ảnh/video bất kỳ,
  **BG / Text** tạo nền/chữ dễ đọc, **Fix contrast** sửa cặp Text/BG thiếu
  tương phản, card preview xem trước trên mẫu bar/terminal, và chế độ
  Normal/Deutan/Protan để kiểm tra khả năng nhìn màu. Bật **Live terminal
  palette** để terminal đang mở đổi màu theo OSC 4/10/11/12 ngay khi chọn màu;
  Cava cũng reload gradient theo palette hiện tại.
- **Saved themes**: đặt tên rồi **Save**, bấm tên để load, bấm **×** để xoá,
  **Import** file JSON, **Export** palette hiện tại ra đường dẫn bất kỳ, hoặc
  **Copy JSON** để dán vào clipboard. Theme lưu tại
  `~/.local/state/virtual-paradise/themes/`; CLI tương ứng là
  `vp-theme.sh save|list|load|export|import|delete`.
- **Palette có sẵn**: Default (Cyberpunk và Neon cũ trộn 50/50), Catppuccin,
  Tokyo Night, Gruvbox, Nord, Everforest, Kanagawa, Rosé Pine, Hackerman,
  Dracula, Mono. Mỗi palette
  đổi màu chrome, terminal, GTK, widget trên bar và cả splash greetd. Màu
  vùng chọn (`selection`) luôn là 30% accent pha trên nền để chữ trên đó vẫn
  dễ đọc.
- **Artwork**: tạo wallpaper duotone từ wallpaper hiện tại (frame video hoặc
  ảnh, fallback ảnh preview của theme) theo Background/Accent (**Tint wallpaper**),
  hoặc **Restore** wallpaper trước đó. Splash greetd tự theo palette nên không
  có artwork riêng để tint. Cần ImageMagick (installer tự cài).
- **Actions**: âm thanh UI, terminal/Cava live,
  diagnose, verify pins, repair bar, logs.
- Bật **Automatic location** cho weather (mặc định tắt vì lý do riêng tư).

Mọi thay đổi được ghi vào `~/.config/omarchy/shell.json` và áp dụng ngay.

## Màn hình và cỡ chữ

- **Màn hình**: dùng **Tools > Displays** (panel Display của Omarchy 4.6) hoặc
  `omarchy hyprland monitor ...`. Theme không ghim scale hay cổng nào.
- **Cỡ chữ**: theme không đặt cỡ chữ; chỉnh trong config terminal của bạn hoặc
  bằng `omarchy display text size <9-20>`.

## Weather

Weather không tự đoán vị trí theo IP. Lần đầu mở panel sẽ có hai lựa chọn:

- **USE MY LOCATION** — cho phép wttr.in ước lượng vị trí theo IP.
- **SET CITY** — nhập thành phố và lưu toạ độ.

## Kiểm tra palette

```bash
omarchy agent look theme ~/.config/omarchy/themes/virtual-paradise
```

Lệnh của Omarchy vẽ một desktop mẫu và liệt kê lỗi tương phản. Dòng "no
backgrounds" là bình thường: wallpaper nằm ở
`~/.config/omarchy/backgrounds/virtual-paradise/` để đổi theme nhanh.

## Chẩn đoán & gỡ lỗi

```bash
./install.sh diagnose
./install.sh diagnose --output ~/vp-report.txt
```

Báo cáo gồm hệ thống, git revision, XDG paths, trạng thái theme/plugin, pin
drift, màu splash greetd, boot time và lỗi shell gần đây. Không cần sudo,
không thay đổi cấu hình.

## Gỡ cài đặt

```bash
./uninstall.sh
```

Uninstaller chuyển sang một theme gốc của Omarchy (splash greetd đổi màu theo),
khôi phục backup, gỡ plugin, hook, các dòng menu và unit systemd, dọn theme
SDDM/Plymouth do bản 1.x để lại (nếu có sudo), và giữ `shell.json` nếu không
có bản gốc đáng tin cậy. Bản sao tự chứa ở
`~/.local/bin/uninstall-virtual-paradise` vẫn chạy được khi đã xoá repo.

## Kiểm thử

```bash
./tests/run.sh            # toàn bộ
./tests/run.sh tc1 tc30   # một số nhóm
```

Bộ test chạy trong HOME sandbox, mọi lệnh có thể chạm tới phiên làm việc thật
(restart shell, gsettings, pkill, quickshell...) đều được thay bằng shim.

## Lộ trình

Xem [ROADMAP.md](ROADMAP.md) để biết các phase đã giao, giới hạn hiện tại và
kế hoạch tiếp theo.

## Giấy phép

MIT — xem [LICENSE](LICENSE).
