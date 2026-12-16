# Linux-specific configuration (shell-agnostic)
# Works with both bash and zsh

# pbcopy/pbpaste aliases for Linux (using xclip)
alias pbcopy='xclip -selection clipboard'
alias pbpaste='xclip -selection clipboard -o'

# k9s alias if installed from source
if [ -d "/home/alex/src/github.com/derailed/k9s" ]; then
  alias k9s="/home/alex/src/github.com/derailed/k9s/execs/k9s"
fi

# Homebrew on Linux
if command -v brew >/dev/null 2>&1; then
  eval "$(brew shellenv)"
fi

# SSH agent: reuse one agent across sessions via a fixed socket, start it if
# needed, and load default keys (~/.ssh/id_*) when none are loaded yet.
# A working agent (e.g. forwarded via ssh -A) is left untouched.
if command -v ssh-agent >/dev/null 2>&1; then
  ssh-add -l >/dev/null 2>&1
  if [ $? -eq 2 ]; then
    export SSH_AUTH_SOCK="${XDG_RUNTIME_DIR:-$HOME/.ssh}/ssh-agent.sock"
    ssh-add -l >/dev/null 2>&1
    if [ $? -eq 2 ]; then
      rm -f "$SSH_AUTH_SOCK"
      eval "$(ssh-agent -s -a "$SSH_AUTH_SOCK")" >/dev/null
    fi
  fi
  if ! ssh-add -l >/dev/null 2>&1 && [ -t 0 ]; then
    ssh-add 2>/dev/null
  fi
fi
