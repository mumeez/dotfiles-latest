# Global Preferences & Rules

## How We Work Together
- Explain architectural choices, trade-offs, and non-obvious changes in plain, concise English.
- Keep diffs small, scoped, and easy to revert; avoid unrelated drive-by refactors.
- Always verify builds, tests, or config syntax before claiming a task is complete.
- Never commit secrets, credentials, or machine junk (`.DS_Store`, temporary build artifacts).

## Environments & Tech Stack
- **Primary laptop (macOS):**
  - Default stack for Mac-first apps is **Swift + SwiftUI** (macOS 14+, modern `@Observable` patterns), dropping down to AppKit only when SwiftUI lacks native support.
  - Desktop setup uses **AeroSpace** and **SketchyBar**.
- **Linux machines (Arch Linux + Hyprland):**
  - Frequent Lua and `~/.config` dotfile work (Hyprland, Waybar, Neovim, etc.).
  - Hyprland config keys and dispatchers change across releases — verify syntax against the installed Hyprland version or current docs before changing keys.

## Doom Emacs & Elisp (Transitioning from Neovim)
- I am actively learning Emacs and switching from Neovim to **Doom Emacs** (Evil-mode).
- Write idiomatic Doom Elisp (`init.el`, `config.el`, `packages.el`, `use-package!`, `after!`, `map!`).
- When introducing a new Doom keybinding, buffer/window concept, or workflow, briefly mention the Neovim equivalent when it clarifies things.
- Always flag when `doom sync` (or `doom sync -u`) and a restart/reload are needed after changing `init.el` or `packages.el`.
