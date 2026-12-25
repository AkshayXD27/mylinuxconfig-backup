# Setup Backup — Arch + Hyprland + Serpantinum + Terminal

Snapshot of every configuration file created or modified during this session, plus notes on why each change was made and how to restore it.

**Date:** 2026-12-24
**System:** Arch Linux, Hyprland 0.57.2 (Lua config), Serpantinum 2.7.4, Kitty, fish 4.9.3, Starship 1.28.1, fastfetch 2.73.1

## Folder layout

Two copies of every file are included:

- `copies/` — flat, plainly named copies for easy browsing:
  `monitors.lua`, `windowrules.lua`, `hyprland.lua`, `hypr-autofit-monitor`, `bashrc`, `kitty.conf`, `fastfetch-config.jsonc`, `arch_badge.txt`, `fish-config.fish`, `starship.toml`
- Mirrored paths at the root of this folder (e.g. `.config/kitty/kitty.conf`, `.local/bin/hypr-autofit-monitor`) matching `~/` for direct `cp` restore.

| Backup file | Live location | Status |
| --- | --- | --- |
| `.config/hypr/config/monitors.lua` | `~/.config/hypr/config/monitors.lua` | modified |
| `.config/hypr/config/windowrules.lua` | `~/.config/hypr/config/windowrules.lua` | created (VS Code transparency) |
| `.config/hypr/hyprland.lua` | `~/.config/hypr/hyprland.lua` | modified (loads windowrules) |
| `.local/bin/hypr-autofit-monitor` | `~/.local/bin/hypr-autofit-monitor` | created (executable) |
| `.config/kitty/kitty.conf` | `~/.config/kitty/kitty.conf` | modified |
| `.config/fastfetch/config.jsonc` | `~/.config/fastfetch/config.jsonc` | created |
| `.config/fastfetch/arch_badge.txt` | `~/.config/fastfetch/arch_badge.txt` | created |
| `.config/fish/config.fish` | `~/.config/fish/config.fish` | created |
| `.config/starship.toml` | `~/.config/starship.toml` | created |
| `.bashrc` | `~/.bashrc` | modified |

## 1. Monitor sizing & wallpaper on hotplug

### Problem
- A wildcard `mode = "preferred"` rule made the native 1920×1080 Monitor (HDMI-A-1) run at 3840×2160@60, so everything looked half-size. EDID confirmed native DTD is 1920×1080@144, but this HDMI link only exposes up to 120 Hz.
- Serpantinum caches wallpapers per output name (`~/.cache/serpantinum/wallpaper/current_<OUTPUT>`). A newly plugged monitor had no cache entry, so its `wallpaper-bg` layer stayed blank.

### Changes
- **`~/.config/hypr/config/monitors.lua`** — explicit rules replacing `preferred`:
  - `eDP-1` (KDC laptop): `1920x1080@60`, `0x0`, scale `1.0`
  - `HDMI-A-1` (Monitor): `1920x1080@120`, `1920x0`, scale `1.0`
  - `hl.on("monitor.added", ...)` and `hl.on("hyprland.start", ...)` invoke `~/.local/bin/hypr-autofit-monitor <name>`.
- **`~/.local/bin/hypr-autofit-monitor`** (new) — on any new/unknown output:
  - reads native resolution from EDID (`/sys/class/drm/card*-<OUTPUT>/edid`) so a 1080p panel advertising 4K stays at 1080p,
  - picks the highest available refresh rate at that resolution, computes a DPI-aware scale, and places the monitor to the right of existing displays via `hyprctl repl 'hl.monitor({...})'`,
  - waits for Serpantinum's `wallpaper-bg` layer, then applies the active wallpaper to the new screen via `serpantinum ipc call wallpaper setWallpaper <name> <path> fade`,
  - logs actions to `~/.local/state/hypr-autofit-monitor.log`.
  - Explicit-rule monitors (`eDP-1`, `HDMI-A-1`) are left alone by the mode/scale logic.

### Notes
- `~/.config/serpantinum/settings.json` was **not** changed: `display.monitors.eDP-1.enabled = false` is the gamma-filter toggle, not monitor power.
- Serpantinum already uses `Image.PreserveAspectCrop`, so wallpapers fill any resolution/aspect ratio without stretching or letterboxing.
- Verified with `hyprctl monitors`, `hyprctl configerrors` (empty), and a temporary `hyprctl output create headless` hotplug test.

## 2. Terminal startup: Arch logo + system info

### Changes
- **`~/.config/fastfetch/config.jsonc`** (new) — side-by-side layout (`logo.position = "left"`), compact info block showing OS, Host, Kernel, Uptime, Shell, WM, Displays, CPU, GPU, RAM, Swap, Disk (`/`), Battery. Packages and IP were removed per request. Keys in Arch blue (`#1793D1`), values in `#e0e0e0`, separator `#5a5a5a`.
- **`~/.config/fastfetch/arch_badge.txt`** (new) — custom compact Arch "A" logo (7 core lines, 16 columns): classic silhouette with a `✦` apex sparkle, bold blue→cyan gradient (`#0E74CD` → `#1793D1` → `#75CFF7`), icy-white core highlights (`#DCF5FF`) on `,,`/`|  |`, and a dim `A R C H` caption. Uses fastfetch color placeholders `$1`–`$5` mapped in `config.jsonc`.
- **`~/.bashrc`** (modified) — color-matched `PS1` (Obsidian grays + Arch blue `$`) and `fastfetch` on interactive TTY bash shells. Guarded by `-t 0`, `TERM != dumb`, and `NO_MOTD` opt-out; prints even when nested (e.g. entering `bash` from fish).
- **`~/.config/fish/config.fish`** (new) — clears `fish_greeting`, initializes Starship, and runs `fastfetch` on interactive TTY fish shells (also respects `NO_MOTD=1`).
  - Earlier guards (`KITTY_WINDOW_ID`, `SHLVL`, minimum terminal width) were removed because they suppressed the banner when Firefox or another app was active; the compact logo now fits even an 80×24 window (21 rows × 77 columns max).

## 3. Fish + Starship prompt

- User already set the login shell to `/usr/bin/fish` (`getent passwd akshay`); no `chsh` was performed.
- **`~/.config/starship.toml`** (new) — two-line Obsidian/Arch-neon prompt:
  ```
  ╭─ akshay@archlinux · ~
  ╰─❯
  ```
  Cyan username (`#75CFF7`), gray host, Arch-blue directory (`#1793D1`), dim steel frame (`#5a7a94`), cyan `❯` (red on error), git branch/status, Python/Node/Rust/Go/Java versions, and command duration (> 2 s). `add_newline = true` separates it from the fastfetch banner. Missing `$line_break` in an earlier draft was fixed.

## 4. Kitty appearance

- **`~/.config/kitty/kitty.conf`** (modified):
  - `font_family Iosevka Nerd Font` (installed Nerd Font for Starship icons; previous `JetBrains Mono` was not installed)
  - `background_opacity 0.57` (final value; went 1.0 → 0.82 → 0.68 → 0.72 → 0.57)
  - `dynamic_background_opacity yes`
  - `initial_window_width 100c`, `initial_window_height 28c`, `window_padding_width 8`
  - `hide_window_decorations yes`, `confirm_os_window_close 0`, `remember_window_size no`, `scrollback_lines 2000`, `wheel_scroll_min_lines 1`, `enable_audio_bell no`, `cursor_trail 1`
  - The `# >>> serpantinum theme >>>` include of `themes/serpantinum.conf` was preserved unchanged.
- Hyprland's compositor blur (`decoration.blur` in `settings.lua`) was already enabled; no Hyprland decoration settings were changed.

## 5. VS Code / Code - OSS transparency

- **`~/.config/hypr/config/windowrules.lua`** (new), loaded from `~/.config/hypr/hyprland.lua`:
  ```lua
  hl.window_rule({
    match = { class = "^(code|code-oss|Code)$" },
    opacity = "0.57 override 0.57 override",
  })
  ```
  This uses Hyprland's compositor opacity rule (VS Code has no built-in Linux opacity setting), matching Kitty's `0.57`. Verified the window class is `code-oss` (`StartupWMClass=code-oss`), `hyprctl configerrors` is empty, and the `override` flag makes it absolute rather than multiplied by global opacity. Adjust the two `0.57` values if you want VS Code slightly more readable than Kitty.

## Verification performed
- `hyprctl monitors`, `hyprctl configerrors`, `hyprctl layers` (wallpaper-bg on both outputs)
- `edid-decode /sys/class/drm/card1-HDMI-A-1/edid` (native 1920×1080@144)
- Temporary virtual output hotplug test for `hypr-autofit-monitor`
- `fastfetch` output dimensions (21 rows × 77 cols max, fits 80×24 and Kitty's 100×28)
- `fish -n ~/.config/fish/config.fish`, interactive fish/bash PTY tests, `starship prompt` output
- Kitty config parse via `kitty.config.load_config` (no bad lines)

## Restore

Copy any file back to its live location, e.g.:

```bash
cp Setup-Backup/.config/kitty/kitty.conf ~/.config/kitty/kitty.conf
cp Setup-Backup/.config/fastfetch/arch_badge.txt ~/.config/fastfetch/arch_badge.txt
cp Setup-Backup/.local/bin/hypr-autofit-monitor ~/.local/bin/hypr-autofit-monitor
chmod +x ~/.local/bin/hypr-autofit-monitor
hyprctl reload
```

To suppress the startup banner temporarily without editing files: `NO_MOTD=1` in the environment.
