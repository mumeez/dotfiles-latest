# Source .zshrc for interactive login shells (needed for terminals like Ghostty)
if [[ -o interactive ]] && [ -f "$HOME/.zshrc" ]; then
  source "$HOME/.zshrc"
fi
