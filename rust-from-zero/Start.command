#!/bin/zsh
cd "$(dirname "$0")" || exit 1
export PATH="$HOME/.cargo/bin:/usr/local/bin:/opt/homebrew/bin:$PATH"
if [[ -f index.html ]]; then open index.html; fi
exec python3 ./learn
