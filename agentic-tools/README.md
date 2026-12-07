# agentic-tools

Portable configuration, global rules, custom agents, and skills for my AI / agentic coding stack (Claude Code · Antigravity / Gemini · OpenCode · Ollama).

> **Privacy note:** All API keys, OAuth tokens, auth files, session logs, caches, and machine-specific hostnames/paths have been stripped before committing.

## Structure

```text
agentic-tools/
├── rules/
│   ├── CLAUDE.md                        # Shared global agent rules (~/.claude/CLAUDE.md, symlinked to ~/.agents/AGENTS.md & ~/.config/opencode/AGENTS.md)
│   └── GEMINI.md                        # Antigravity / Gemini global rules (~/.gemini/config/GEMINI.md)
├── skills/                              # 19 reusable agent skills + .skill-lock.json
├── claude/
│   ├── settings.json                    # Claude Code settings & SessionStart hooks
│   └── agents/                          # 5 Impeccable review/asset/docs subagents
├── gemini/
│   ├── config.json                      # Antigravity plugin list & Dracula UI theme settings
│   ├── settings.json                    # Gemini CLI settings
│   └── antigravity-cli-settings.json    # Antigravity CLI color scheme
├── opencode/
│   ├── opencode.json                    # Models (Ollama local + default agent) & subagent colors/temps
│   ├── config.toml                      # MCP servers (filesystem, context7, exa, sentry)
│   ├── tui.json                         # TUI notifications/sound settings
│   └── agents/                          # 9 custom OpenCode agents (orchestrator, code-reviewer, debug-agent, etc.)
└── scripts/
    └── ai-stack.sh                      # Local Ollama start/stop/status helper
```

## Included Skills (`skills/`)

| Category | Skills |
|---|---|
| **Personal / Dotfiles** | `aerospace`, `sketchybar`, `rex` |
| **Engineering Workflow** | `brainstorming`, `writing-plans`, `test-driven-development`, `systematic-debugging`, `using-git-worktrees`, `verification-before-completion`, `writing-skills` |
| **Design & Frontend** | `impeccable`, `emil-design-eng`, `frontend-design`, `web-design-guidelines` |
| **Apple / SwiftUI** | `swiftui-expert-skill` |
| **Documents** | `docx`, `pdf`, `pptx`, `xlsx` |

## Setting Up on a New Machine

Assuming this repo is cloned at `~/github/dotfiles-latest`:

### 1. Global Rules & Shared Skills

```bash
mkdir -p ~/.claude ~/.agents/skills ~/.gemini/config ~/.config/opencode

# Global rules (single source of truth for Claude, Agents, and OpenCode)
ln -sfn ~/github/dotfiles-latest/agentic-tools/rules/CLAUDE.md ~/.claude/CLAUDE.md
ln -sfn ~/.claude/CLAUDE.md ~/.agents/AGENTS.md
ln -sfn ~/.claude/CLAUDE.md ~/.config/opencode/AGENTS.md
ln -sfn ~/github/dotfiles-latest/agentic-tools/rules/GEMINI.md ~/.gemini/config/GEMINI.md

# Skills (symlinked into ~/.claude/skills and ~/.agents/skills)
ln -sfn ~/github/dotfiles-latest/agentic-tools/skills ~/.claude/skills
for skill in ~/.claude/skills/*/; do
  name="$(basename "$skill")"
  ln -sfn "$skill" ~/.agents/skills/"$name"
done
cp ~/github/dotfiles-latest/agentic-tools/skills/.skill-lock.json ~/.agents/.skill-lock.json
```

### 2. Claude Code

```bash
ln -sfn ~/github/dotfiles-latest/agentic-tools/claude/settings.json ~/.claude/settings.json
ln -sfn ~/github/dotfiles-latest/agentic-tools/claude/agents ~/.claude/agents
```

### 3. Antigravity & Gemini CLI

```bash
mkdir -p ~/.gemini/config ~/.gemini/antigravity-cli
cp ~/github/dotfiles-latest/agentic-tools/gemini/config.json ~/.gemini/config/config.json
cp ~/github/dotfiles-latest/agentic-tools/gemini/settings.json ~/.gemini/settings.json
cp ~/github/dotfiles-latest/agentic-tools/gemini/antigravity-cli-settings.json ~/.gemini/antigravity-cli/settings.json
```

Installed Antigravity plugins (reinstall via Antigravity plugin marketplace on a fresh machine, then sign in):
- `canva` (`antigravity-plugins-partners/plugin/canva`)
- `figma` (`antigravity-plugins-partners/plugin/figma`)
- `gdocs` (`antigravity-plugins-official/plugin/gdocs`)
- `gemini-api` (`antigravity-plugins-official/plugin/gemini-api`)
- `swarm` (built-in, enabled)

### 4. OpenCode

```bash
mkdir -p ~/.config/opencode
ln -sfn ~/github/dotfiles-latest/agentic-tools/opencode/opencode.json ~/.config/opencode/opencode.json
ln -sfn ~/github/dotfiles-latest/agentic-tools/opencode/tui.json ~/.config/opencode/tui.json
ln -sfn ~/github/dotfiles-latest/agentic-tools/opencode/agents ~/.config/opencode/agents
cp ~/github/dotfiles-latest/agentic-tools/opencode/config.toml ~/.config/opencode/config.toml
```

> **Note:** In `~/.config/opencode/config.toml`, update `~/Developer` in `[mcp.servers.filesystem]` to an absolute path (e.g. `/Users/<you>/Developer`) if your MCP runtime does not expand `~`.

### 5. Local Ollama Helper Script

```bash
mkdir -p ~/scripts
ln -sfn ~/github/dotfiles-latest/agentic-tools/scripts/ai-stack.sh ~/scripts/ai-stack.sh
```

Recommended `~/.zshrc` aliases:

```zsh
alias gc='gemini'
alias oc='opencode'
alias ai-start='~/scripts/ai-stack.sh start'
alias ai-stop='~/scripts/ai-stack.sh stop'
alias ai-status='~/scripts/ai-stack.sh status'
```
