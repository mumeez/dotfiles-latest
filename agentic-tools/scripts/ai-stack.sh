#!/bin/bash
# Ollama Control — start/stop the local LLM server

case $1 in
  "start")
    echo "🦙 Starting Ollama..."
    if ! pgrep -x "Ollama" > /dev/null; then
      open -a "Ollama"
      echo "✅ Ollama is booting. Give it a few seconds."
    else
      echo "✅ Ollama is already running."
    fi
    ;;

  "stop")
    echo "🦙 Stopping Ollama..."
    if pgrep -x "Ollama" > /dev/null; then
      killall Ollama 2>/dev/null
      echo "✅ Ollama stopped."
    else
      echo "✅ Ollama wasn't running."
    fi
    ;;

  "status")
    if pgrep -x "Ollama" > /dev/null; then
      echo "🦙 Ollama is running."
      curl -s http://localhost:11434/api/tags | python3 -c "
import json, sys
data = json.load(sys.stdin)
for m in data.get('models', []):
    print(f'  • {m[\"name\"]}  ({m[\"size\"]/1e9:.1f} GB)')
" 2>/dev/null || echo "  (models not loaded yet)"
    else
      echo "🦙 Ollama is not running."
    fi
    ;;

  *)
    echo "Usage: ai-start | ai-stop | ai-status"
    echo ""
    echo "  ai-start   Start Ollama in the background"
    echo "  ai-stop    Stop Ollama"
    echo "  ai-status  Check if Ollama is running"
    ;;
esac
