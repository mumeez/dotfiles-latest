# --- 1. ENVIRONMENT VARIABLES ---
export EDITOR='nvim'
export VISUAL='nvim'
export MACOSX_DEPLOYMENT_TARGET=15.0
export OLLAMA_ORIGINS="*"
export OLLAMA_HOST="127.0.0.1:11434"

# Run fastfetch on new shell (only when not in tmux)
if [ -z "$TMUX" ] && command -v fastfetch &>/dev/null; then
  fastfetch
fi

# Welcome message on new shell (only when not in tmux)
#if [ -z "$TMUX" ]; then
#  echo "Welcome Back mumeez! 🦂"
#fi

# --- 2. HOMEBREW SETUP ---
eval "$(/opt/homebrew/bin/brew shellenv)"

# --- 3. THE "COOL" ALIASES ---
alias ls='eza --icons --group-directories-first'
alias ll='eza -lh --icons --group-directories-first'
alias la='eza -lah --icons --group-directories-first'
alias cat='bat'
alias top='btop'

# Shortcuts for your favorite tools
alias v='nvim'
alias y='yazi'
alias gc='gemini'
alias oc='opencode'
alias confz='nvim ~/.zshrc'
alias reload='source ~/.zshrc'

# --- 4. SHELL POLISH ---
# Initialize oh-my-posh prompt
eval "$(oh-my-posh init zsh --config ~/Library/Application\ Support/oh-my-posh/themes/catppuccin_macchiato_custom.omp.json --eval)"

# Set up FZF (Fuzzy Finder) integration
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# Zoxide init (must be at end to override cd)
eval "$(zoxide init zsh)"

# Kitty Shell Integration
if [ "$TERM" = "xterm-kitty" ]; then
  alias ssh="kitty +kitten ssh"
fi

# Local Scripts Folder
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.config/emacs/bin:$PATH"

# Add Syntax Highlighting
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Add Autosuggestions (The "remembering" part)
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# opencode
export PATH=$HOME/.opencode/bin:$PATH

# OpenTUI notifications inside Rex (Rex supports OSC 9, not OSC 99)
if [[ "${TERM_PROGRAM:-}" == "rex" ]]; then
  export OPENTUI_NOTIFICATION_PROTOCOL=osc9
  export OPENTUI_NOTIFICATIONS=1
fi

# Keep Ollama models loaded for 10 minutes between requests
export OLLAMA_KEEP_ALIVE=10m

# --- OLLAMA CONTROL ---
alias ai-start="~/scripts/ai-stack.sh start"
alias ai-stop="~/scripts/ai-stack.sh stop"
alias ai-status="~/scripts/ai-stack.sh status"

# Kill Ollama completely
alias ollama-quit="osascript -e 'tell application \"Ollama\" to quit' 2>/dev/null; pkill -9 -f 'Ollama' 2>/dev/null; pkill -9 -f 'ollama serve' 2>/dev/null || true"



# pnpm
export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

# Machine-specific overrides & secrets (not tracked in git)
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
