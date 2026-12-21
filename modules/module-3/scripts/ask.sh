#!/usr/bin/env bash
# Ask the model one question. Time it:  time bash ask.sh
PORT="${LAB_PORT:-8000}"
if command -v curl >/dev/null 2>&1; then
  curl -s --max-time 10 "http://127.0.0.1:$PORT/ask" || { echo "llm-serve is not answering on port $PORT"; exit 1; }
else
  python3 -c "import urllib.request,sys; print(urllib.request.urlopen('http://127.0.0.1:$PORT/ask', timeout=10).read().decode(), end='')" \
    2>/dev/null || { echo "llm-serve is not answering on port $PORT"; exit 1; }
fi
