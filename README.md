# dotfiles-latest

Personal macOS dotfiles for my daily setup (Apple Silicon · OmniWM · Doom Emacs · Ghostty / Kitty · Rex · Diver · Seeker).

## Included Configs

| Directory | App / Tool |
|---|---|
| `omniwm/` | OmniWM tiling window manager & OmniShell status bar (`~/.config/omniwm/`) |
| `aerospace/` | AeroSpace tiling window manager (`~/.aerospace.toml`) *(archived — previous WM/bar setup kept for reference)* |
| `sketchybar/` | SketchyBar status bar (Lua / SbarLua) *(archived — previous WM/bar setup kept for reference)* |
| `borders/` | JankyBorders active window borders *(archived — previous WM/bar setup kept for reference)* |
| `doom/` | Doom Emacs (`init.el`, `config.el`, `packages.el`) |
| `nvim/` | Neovim configuration |
| `ghostty/` | Ghostty terminal |
| `kitty/` | Kitty terminal & themes |
| `tmux/` | tmux configuration (`~/.tmux.conf`) |
| `diver/` | [Diver](https://github.com/mumeez/Diver) macOS file manager config |
| `seeker/` | [Seeker](https://github.com/mumeez/Seeker) e-ink Markdown & EPUB app config |
| `rex/` | Rex terminal multiplexer config |
| `fastfetch/` | Fastfetch system info config |
| `btop/` | btop system monitor config |
| `zsh/` | Zsh shell config (`~/.zshrc`, `~/.zprofile`, `~/.zshenv`) |
| `oh-my-posh/` | Custom Catppuccin Macchiato Oh My Posh prompt theme |
| `topgrade/` | Topgrade system updater config (`~/.config/topgrade.toml`) |
| `linearmouse/` | LinearMouse mouse/trackball settings (`~/.config/linearmouse/`) |
| `cava/` | Cava audio visualizer config, themes, and shaders |
| `Brewfile` | Homebrew taps, formulae, casks, and global npm packages (`brew bundle`) |
| `orcaslicer/` | OrcaSlicer 2.5+ profiles for Elegoo Neptune 4 Pro (0.4mm stainless steel nozzle, SUNLU filaments, modern process presets & calibration guide) |
| `agentic-tools/` | AI / agentic coding stack (global rules, 19 skills, Claude Code, Antigravity/Gemini, OpenCode agents & MCP, Ollama script) |

## My Apps (Mumeez)

All four offline-first apps from [mumeez.org](https://mumeez.org) — **Diver** and **Seeker** track their macOS dotfiles above; **Bidder** and **Loner** don't use `~/.config/` dotfiles (they are not Homebrew casks):

- **[Diver](https://github.com/mumeez/Diver)** — macOS file manager (`diver/`)
- **[Seeker](https://github.com/mumeez/Seeker)** — e-ink Markdown & EPUB reader/writer (`seeker/`)
- **[Bidder](https://github.com/mumeez/Bidder)** — construction & remodel estimator (Web + Tauri v2)
- **[Loner](https://github.com/mumeez/mumeez-Loner)** — pocket e-ink reader, Markdown writer & El Faro desk clock (CrowPanel 5.79" ESP32-S3; `platformio` and `hidapi` are included in `Brewfile`)

> **Note:** Shell secrets and machine-specific environment variables (e.g. `~/.zshrc.local`) are intentionally excluded from this public repository.
