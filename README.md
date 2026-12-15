# Fedora KDE Plasma Gruvbox dotfiles

This repository recreates my Fedora KDE Plasma setup. It mixes Windows and Sway: windows float and you switch apps from the taskbar, but there are six separate workspaces driven from the keyboard. The desktop uses Breeze Charcoal colours with a steel-blue accent, bluegrey Papirus folders and the Inter font. The terminals and editors use stock Gruvbox Dark Hard with JetBrains Mono and no ligatures.

![Plasma desktop with the bottom panel and nothing open](screenshot-desktop.webp)

![Plasma desktop with a Ghostty window showing the Starship prompt](screenshot-terminal.webp)

<sub>Both taken on a fresh Fedora 45 install after running `install.sh`.</sub>

## Install on Fedora

From a fresh Fedora KDE installation:

```bash
sudo dnf install -y git
git clone https://github.com/fakelozic/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh            # add --system for the system tweaks below
```

Run it from inside a Plasma session so it can apply the KDE settings. From anywhere else it installs the files and tells you to run it again inside Plasma.

The first run on a fresh install only installs Fedora's pending updates, then offers to reboot. Run `./install.sh` again after the reboot to do the rest. The installation media ships the release packages, and Plasma 6.8.1, for example, draws the panel clock larger than its configured size; 6.8.2 fixes that.

The script is safe to run again. Before writing anything, it copies the existing files to:

```text
~/.local/state/dotfiles-backups/YYYYMMDD-HHMMSS-XXXXXX/
```

That includes the KDE config files it changes (`kdeglobals`, `kwinrc`, `kglobalshortcutsrc` and others). Each run gets its own backup directory.

It installs the Fedora packages the configuration uses:

- Ghostty, from the `scottames/ghostty` COPR repository;
- Alacritty, tmux, Zsh and Vim;
- `ripgrep`, `eza`, `bat`, `fd`, `fastfetch` and `wl-clipboard`;
- Papirus icons, Breeze cursors and the Inter font;
- the C compiler, `make`, `unzip` and `tree-sitter-cli` that the editor setup needs.

Then it installs the developer tools:

| Tool | Installed by | Updated with |
|---|---|---|
| Go, Node.js (with npm), pnpm, GitHub CLI (`gh`), Neovim, Zig and ZLS | [mise](https://mise.jdx.dev), from `mise/config.toml` | `mise upgrade` |
| codex | mise, from npm (`npm:@openai/codex`) | `mise upgrade` |
| Bun | its installer, `bun.sh/install` | `bun upgrade` |
| nub | its installer, `nubjs.com/install.sh` | itself |
| opencode | its installer, `opencode.ai/v2/install` | `opencode upgrade` |
| Claude Code | its installer, `claude.ai/install.sh` | itself |
| Rust | rustup, `sh.rustup.rs` | `rustup update` |
| Starship | its installer, `starship.rs/install.sh`, into `~/.local/bin` | `devup` |

mise itself comes from its installer, `mise.run`, into `~/.local/bin`.

`devup` updates them in one go: `mise self-update`, `mise upgrade` (the global tools only), `bun upgrade`, `nub upgrade`, `rustup update`, and Starship when GitHub has a newer release (its installer asks for sudo, since Starship lives in `/usr/local/bin`). It lists anything that failed at the end. Claude Code and opencode also update themselves, and T3 Code keeps its own providers current. Tools that are already installed are left alone. The installers never edit your shell files; their `PATH` entries are in `zsh/.zshrc.local`. All tools are always the latest release, so unlike the Nerd Font below they are not pinned to a checksum.

It also installs JetBrainsMono Nerd Font and Oh My Zsh, and makes Zsh your login shell. Before replacing any configuration it checks for Neovim 0.12.0 or later and `tree-sitter-cli` 0.26.1 or later.

Starship is skipped when it is already installed anywhere on `PATH`. If it is ever missing, the bundled Gruvbox Oh My Zsh theme draws the same prompt.

Installer options:

```bash
./install.sh --files-only         # only copy files: no packages, tools, login shell or KDE settings
./install.sh --skip-kde           # copy the KDE files but leave Plasma's settings alone
./install.sh --skip-update        # do not install pending Fedora updates first
./install.sh --system             # also apply system/ (asks for sudo)
./install.sh --skip-nvidia
./install.sh --skip-shell-change
./install.sh --skip-reload        # do not reload a running tmux
```

## KDE Plasma

The installer applies these settings to the running session:

- **Look:**
  - Breeze Charcoal Panel Plasma style and the Breeze Charcoal colour scheme (`kde/BreezeCharcoal.colors`), with the accent saved as steel blue `#477791`;
  - Breeze cursors and window decorations with no borders;
  - a small shadow and no splash screen.
- **Folder icons:** `kde/build-folder-icons` builds `Papirus-Dark-Bluegrey`, which is Papirus-Dark with bluegrey folders, in `~/.local/share/icons`. It copies the icons rather than linking them, so Flatpak apps show them too. Run it with another Papirus colour (for example `kde/build-folder-icons teal`) to make a different variant. `kde/build-folder-icons spike` makes `Papirus-Dark-Spike`, Papirus's blue folders recoloured lavender; the installer builds it too. Zen, Ghostty and Brave keep their own app icons instead of Papirus's versions; the list is `keep_apps` in the script.
- **Fonts:** Inter 10 for the interface (9 for the smallest text) and JetBrains Mono 12 for fixed width. `fontconfig/fonts.conf` makes the generic `monospace` font JetBrainsMonoNL, the no-ligatures build.
- **Windows:**
  - focus follows the mouse;
  - six virtual desktops in one row (per-output), switching instantly;
  - 0.5× animation speed, blur on (strength 11, noise 6), translucent menus (80%) and move/resize (91%), and the slide effect off.
- **Keyboard:** 250 ms repeat delay and 35 repeats per second. The Razer Viper Mini gets flat pointer acceleration.
- **Wallpaper:** `walls/doom-wall.jpg`, a heavily blurred 4K image in three panels, on both the desktop and the lock screen. The previous one, `walls/cat-wall.jpeg`, is installed next to it in `~/walls`.
- **Spike (optional):** a second look the installer copies but does not apply. `kde/Spike.colors` is near-black graphite with a very faint lavender tint (about a third of the old Midnight Dark's colour) and a lavender `#B2B4DD` accent. It goes with `walls/spike-wall.png` and the `Papirus-Dark-Spike` folders. Its choices:
  - off-white `#E1E2E6` text instead of pure white, so text on near-black does not glare (APCA Lc about 89);
  - title bars and toolbars darker than the content: the darkest part is `#121212`-ish, and file lists and text fields are the lightest (`#18181B`-ish);
  - secondary text and links bright enough for small labels (APCA Lc 60 and 75 or more);
  - unfocused windows show dimmer title and toolbar text, the only focus cue, so side-by-side windows stay fully readable.

  Pick **Spike** under System Settings → Colors & Themes → Colors (or run `kde/apply-colors Spike`), `walls/spike-wall.png` as the wallpaper, and `Papirus-Dark-Spike` under Icons.
- **Gruvbox Anime (optional):** a third look, also copied but not applied. `kde/GruvboxAnime.colors` keeps Gruvbox Hard's charcoal and colours but puts them only where they mean something. It goes with `walls/gruvbox-anime-wall.jpg`. Its rules:
  - text and icons are neutral grey-white, never tinted cream or yellow;
  - amber is only for rare emphasis (warnings, active links), not for anything seen all day;
  - selections and focus are slate, with sliders and the active-app line in soft sage;
  - hover feedback is small, because the eyes are already where the mouse is: the shared Plasma hover (launcher lists, tray popups, menus, window previews) is 80% of Breeze's strength, and hovering a taskbar app only stretches its line and lifts the background a little, never brighter than the active app;
  - inactive apps keep a short grey line that is easy to see, and minimized apps a fainter one;
  - unfocused windows show dimmer title text, as in Spike.

  It has its own Plasma style, `kde/gruvbox-anime-panel` (Breeze Charcoal Panel with Gruvbox Anime's taskbar, slider, tab and hover graphics), so the other schemes keep their own colours. Run `kde/apply-colors GruvboxAnime` to switch to it.
- **Switching looks:** `kde/apply-colors BreezeCharcoal|Spike|GruvboxAnime` applies a colour scheme together with its panel style. It also copies the dimmer unfocused-window titles, which `plasma-apply-colorscheme` leaves out, and keeps the steel-blue accent only for Breeze Charcoal, since a saved accent would replace the other schemes' own selection colours.
- **Terminal:** Ghostty is the default terminal, so Dolphin's "Open Terminal" uses it.
- **GTK apps:** KDE's GTK bridge is restarted so GTK apps pick up the accent straight away.

### Shortcuts

`kde/shortcuts.py` sets these through KDE's shortcut service, so they work immediately. Run `python3 kde/shortcuts.py --check` to see whether anything differs.

| Keys | Action |
|---|---|
| `Meta+1` … `Meta+6` | Switch to desktop 1–6 (`Ctrl+F1`–`F4` keep working) |
| `Meta+Shift+1` … `Meta+Shift+6` | Move the window to desktop 1–6 |
| `Meta+Return` | New Ghostty window |
| `Meta+Shift+Q` | Close the window (`Alt+F4` too) |
| `Meta+F` | Maximize |
| `Meta+Shift+F` | Fullscreen |

Plasma's own shortcuts are unchanged. For example: `Meta+W` (Overview), `Meta+V` (clipboard), `Meta+.` (emoji), `Meta+Shift+Print` (screenshot of an area), `Ctrl+Meta+←/→` (next or previous desktop), and `Meta`+drag to move a window.

### Panel

The installer builds the panel with `kde/panel.js`, a Plasma script, the first time it runs inside Plasma. It replaces Fedora's default panel with a 38 px bottom panel with adaptive opacity. It stays translucent while floating and turns dark charcoal (`#101112`) when a window is maximized. For an existing panel, select **Adaptive** under **Opacity** in panel settings. From left to right, the panel contains

- **Digital Clock:** JetBrainsMono Nerd Font 12, seconds always, 24-hour, and the date as `ddd d MMM` beside the time;
- **Application Launcher**, with a plain circle icon;
- **Icons-only Task Manager**, with your pinned apps (only the ones that are installed);
- **Desktops** (`kde/plasmoids/org.fak3.desktops`): a minimal desktop switcher showing numbers, with the current one in a soft pill; scroll over it to switch desktops;
- **Margins Separator**;
- **RAM Indicator** (`kde/plasmoids/org.fak3.ramindicator`): a slim memory bar that turns blue, green, yellow and then red as usage rises; click it to see memory per app, largest first;
- **System Tray** and **Show Desktop**.

Once a panel holds the Desktops widget, later runs leave the panel alone, so changes you make afterwards are kept. To rebuild it, remove that panel and run the installer again.

## System tweaks (`--system`)

These are in `system/` and are applied only with `--system`. Any file that differs is copied to `*.bak-<timestamp>` first.

- **zram:** `system/zram-generator.conf` makes compressed swap in RAM as large as the RAM, with zstd compression and the highest priority. A swap file is not created.
- **Swap settings:** `system/sysctl.d/99-desktop-memory.conf` sets `swappiness=180` and `page-cluster=0` (the right values for zram), adjusts the memory watermarks, and limits pending disk writes to 256 MB / 1 GB.
- **MGLRU:** `system/tmpfiles.d/mglru-min-ttl.conf` keeps the last second of each app's working memory from being swapped out. When RAM truly runs out, the kernel closes the largest app instead of freezing the desktop.
- **File index:** `/etc/updatedb.conf` gets `PRUNENAMES`, so `plocate` skips `.git`, `node_modules`, `target`, `.venv` and `__pycache__`.
- **dnf:** `/etc/dnf/dnf.conf` gets `max_parallel_downloads=10`.
- **Login screen:** Plasma Login Manager shows `walls/doom-wall.jpg` too.

For additional machine-specific tweaks (DrKonqi coredump caps, inotify/BBR sysctl, Btrfs `noatime`, Baloo exclusions, and optional service/maintenance checks), see [SUGGESTIONS.md](SUGGESTIONS.md).

## Terminals and shell

- **Ghostty** (`ghostty/config.ghostty`):
  - Gruvbox Dark Hard, JetBrains Mono 12 with no ligatures;
  - a 75% opaque background with KWin's blur behind it, for a frosted look. The background is Gruvbox's `#1d2021` a step darker (`#141617`, same hue), so the blurred wallpaper does not wash it out;
  - no title bar (move windows with `Meta`+drag), no padding, no scrollbar;
  - a cursor trail drawn by `ghostty/shaders/cursor_trail.glsl`. Adjust `DURATION` and `OPACITY` at the top of that file.
- **Kitty** (`kitty/`, being tried out next to Ghostty):
  - Gruvbox Hard colours on neutral grey text (the Gruvbox Anime rules), a soft white cursor with a short trail, slate selection, and a 75% opaque background with blur;
  - text pinned to the top-left (`placement_strategy top-left`), so it does not wobble while the window is resized; no outline drawn by Kitty, which always lagged behind a resize; no scrollbar; no bell;
  - a first window that greets with the Catnap fastfetch (`kitty/catnap.sh`), and a plain `fastfetch` in Kitty shows it too;
  - its own Starship prompt (`kitty/starship.toml`): a green `❯` after success, a red `×` and the exit code after a failure;
  - Vim and Neovim switch to `kitty/colors/catnap.vim` inside Kitty, which reads its colours from `kitty.conf`, so the editors always match. Elsewhere they keep Retrobox and Gruvbox.
- **Alacritty:** the same Gruvbox Dark Hard colours and font size, kept as a spare terminal.
- **tmux:** the prefix is `Ctrl+Space`, with `Ctrl+A` as a second prefix; press either twice to pass it to the program in the pane. The status bar uses stock Gruvbox Dark Hard, and the session chip turns from yellow to purple while the prefix is active.
- **fastfetch:** `fastfetch/config.jsonc` shows a Fedora logo in Gruvbox blue next to three sections (system, desktop, hardware), with Nerd Font icons and Gruvbox key colours. Run `fastfetch`.
- **Zsh:** Oh My Zsh with the `git` plugin, plus a one-line Starship prompt with its parts separated by grey pipes:

  ```text
  fak3 .../lsbtw | git:main !1 ?1 (+22 -1) | 47s | exit 1 | jobs 1 | 01:40:14 ❯
  ```

  - It uses plain characters only, no Nerd Font icons, so it reads the same when pasted into a chat or an AI tool. Anything colour shows is also written as text, such as `exit 1` for a failed command.
  - The folder shows its last three levels. Inside a git repo they are counted from the repo's folder, so `~/developer/c/lsbtw` shows as `.../lsbtw`. The host appears after the user only over SSH.
  - The git counts are `!` modified, `+` staged, `?` untracked, `-` deleted, `»` renamed, `=` conflicted, `$` stashes and `↑`/`↓` commits to push or pull. `(+22 -1)` counts lines added and removed since the last commit. A detached HEAD shows as `detached <hash>`, and a rebase or merge in progress as `(REBASING 2/5)`.
  - The duration appears for commands that take 2 s or longer, the exit code only after a failure (`exit 130 INT` for Ctrl+C), and the job count only while jobs run.
  - Aliases: `ezl`, `ezo`, `ezg` and `ezt` list files with `eza`; `pstat` prints permissions; `suup` upgrades DNF and Flatpak; `devup` updates the developer tools that dnf doesn't manage (see below).

## Shell setup for the developer tools

`zsh/.zshrc.local` installs to `~/.zshrc.local`, and `.zshrc` sources it last. It holds the `PATH` entries for the tools above, a few aliases, and the line that starts mise.

- It runs `unset ARGV0` before mise. AppImages such as T3 Code export `ARGV0`, and zsh then hands that name to every program it starts, so mise would think it was a shim and fail. Apps that read your shell's `PATH` (T3 Code, editors) would then miss every mise tool.
- Every install replaces both files, after backing them up. The repository is public, so keep keys and tokens out of `.zshrc.local`.
- Projects can pin their own tool versions in their own `mise.toml`; the global ones in `~/.config/mise/config.toml` apply everywhere else.

## NVIDIA and Secure Boot

When the normal install detects NVIDIA hardware, it enables RPM Fusion, installs the NVIDIA akmod packages and builds the module.

With Secure Boot enabled, you may need to enrol the akmods certificate once before the driver can load:

```bash
sudo kmodgenca -a
sudo mokutil --import /etc/pki/akmods/certs/public_key.der
```

Choose a one-time password, reboot, select **Enroll MOK**, and enter that password. Then let the akmod build finish before rebooting again:

```bash
sudo akmods --force
modinfo -F version nvidia
```

## T3 Code

`t3/themes/doomsday.json`, `t3/themes/spike.json` and `t3/themes/gruvbox-anime.json`, each with its background image, install to `~/.t3/userdata/themes`. Choose **Doomsday**, **Spike** or **Gruvbox Anime** in T3 Code's appearance settings.

Doomsday:

- Dark green Gruvbox-style colours over a blurred version of the desktop wallpaper.
- A frosted-glass sidebar (backdrop blur) and a soft glow behind the chat.
- No animations: an earlier version with a pulsing glow and rising specks kept about a quarter of a CPU core busy while T3 sat idle. The blur on its own costs nothing measurable.

Spike matches the KDE Spike colours:

- The Spike wallpaper blurred (12 px) and dimmed behind the chat, with a dark frosted sidebar.
- Off-white text, lavender `#CACDF4` links and a quiet highlight on the open thread.
- Lavender buttons with dark text. Destructive buttons (Confirm, Delete) use the same style in a soft rose, `#EBA0A7`.
- File and thread links in chat show as lavender labels on a faint lavender pill, so they stand out from the text around them.

Gruvbox Anime matches the KDE Gruvbox Anime colours:

- Neutral grey-white text on charcoal, over a softly blurred copy of the Gruvbox Anime wallpaper.
- A pastel sage Send button; Stop and recording buttons keep their own colours.
- Graphite hovers and slate focus, with no brown or amber fills.
- Quiet peripheral parts: the open thread's row sits one step above the sidebar, and the "Working" status is muted sage instead of bright blue. Usage and context numbers stay readable over their meters.
- Error, warning and update text in soft red, gold and green, readable on every surface.

## Editors

- **Neovim:**
  - transparent Gruvbox, one shared status line and upright comments;
  - Treesitter highlighting for JavaScript, TypeScript/TSX, Go, Rust, Zig, Lua, C and C++;
  - language servers `ts_ls`, `gopls`, `rust_analyzer`, `lua_ls` and `clangd`, installed by Mason, plus `zls` from mise so it can follow each project's Zig version;
  - no Python, Node, Perl or Ruby providers, since no plugin uses them.
- **Vim:** `vim/vimrc` installs to `~/.vimrc`.
  - Vim's built-in Retrobox theme, transparent gutters, relative line numbers and a small status line, with no extra plugins.
  - Yank and paste use the Wayland clipboard through `wl-clipboard`, as they do in Neovim.
  - Fedora's `vim-powerline` package is switched off, so it doesn't replace the status line or start Python on every launch.
- **Default editor:** `.zshrc` sets `EDITOR` and `VISUAL` to `vim`, so git, crontab and sudoedit open Vim instead of Fedora's default, nano.

The normal installer installs and checks the core editor prerequisites, with Neovim and Node.js from mise. With `--files-only`, install them yourself and check them with `./scripts/check-editor-deps`. Go, Rust, Zig and ZLS come with the developer tools. Zig and ZLS both track their latest release, and a new Zig can come out a few weeks before the matching ZLS; a project that needs a matching pair can pin both in its own `mise.toml`, for example `zig = "0.17"` and `zls = "0.17"`.

## Verification

Run the checks from the repository root:

```bash
python3 -m unittest discover -s tests -v
```

They check:

- **Editor prerequisites:** the version checks.
- **Installer:** two installs into a temporary home within the same second. Files arrive in place, Ghostty gets the shader's full path, and each run's backups survive.
- **System tweaks:** applied twice into a temporary root with `sudo` mocked. Each tweak is added only once, and the original files are kept.
- **Folder icons:** the theme is built from real files (no links), the Spike variant has no Papirus blue left, and an unknown colour is refused.
- **Switching looks:** `kde/apply-colors` with the KDE tools mocked. Gruvbox Anime gets its dimmer unfocused titles, its panel style and no saved accent; Breeze Charcoal keeps its accent; an unknown scheme is refused.
- **Shortcuts:** key codes match Qt's.

The installer and system checks need Fedora and a non-root user. Live KDE changes are not tested here, but `python3 kde/shortcuts.py --check` compares the shortcuts against a running session.
