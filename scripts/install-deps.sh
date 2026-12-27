#!/usr/bin/env bash
# Installs everything this Neovim config expects on Debian 13 (trixie).
# Safe to run again: each step skips what's already there.
#
#   bash ~/.config/nvim/scripts/install-deps.sh
#
# Asks for your sudo password once, for the apt step.
set -euo pipefail

step() { printf '\n\033[1;32m==> %s\033[0m\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }

# ── System tools ─────────────────────────────────────────────────────────────
step "System packages (apt)"
packages=(
  git make gcc curl unzip fontconfig # building plugins/parsers, downloads, font cache
  ripgrep fd-find                    # Telescope search
  wl-clipboard xclip                 # system clipboard (Wayland / X11)
  rustup                             # Rust toolchain manager
)
sudo apt-get update
sudo apt-get install -y "${packages[@]}"

# Debian names the fd binary `fdfind`; Telescope finds it either way, but `fd` is handy.
mkdir -p "$HOME/.local/bin"
if ! have fd && have fdfind; then
  ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
fi

# ── Rust ─────────────────────────────────────────────────────────────────────
step "Rust (stable + rust-analyzer, clippy, rustfmt)"
rustup toolchain list | grep -q stable || rustup default stable
rustup component add rust-analyzer clippy rustfmt
case ":$PATH:" in
  *":$HOME/.cargo/bin:"*) ;;
  *) echo "Add ~/.cargo/bin to your PATH (e.g. in ~/.profile) so Neovim finds rust-analyzer." ;;
esac

# ── Node.js (via your existing nvm) ──────────────────────────────────────────
step "Node.js (nvm)"
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
if [ -s "$NVM_DIR/nvm.sh" ]; then
  # shellcheck disable=SC1091
  set +u; . "$NVM_DIR/nvm.sh"
  if ! nvm ls default >/dev/null 2>&1; then
    nvm install --lts
    nvm alias default 'lts/*'
  fi
  set -u
  echo "node $(node --version)"
else
  echo "nvm not found at $NVM_DIR — install Node.js yourself; Mason needs it." >&2
fi

# ── Font: JetBrains Mono NL Nerd Font (no ligatures) ────────────────────────
step "JetBrains Mono NL Nerd Font"
font_dir="$HOME/.local/share/fonts/JetBrainsMonoNLNerdFont"
if fc-list | grep -qi 'JetBrainsMonoNL Nerd Font'; then
  echo "already installed"
else
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  curl -fL --progress-bar -o "$tmp/JetBrainsMono.zip" \
    https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
  mkdir -p "$font_dir"
  unzip -o -q "$tmp/JetBrainsMono.zip" 'JetBrainsMonoNLNerdFont-*.ttf' -d "$font_dir"
  fc-cache -f "$font_dir"
  fc-list | grep -i 'JetBrainsMonoNL Nerd Font' | head -n 3
fi

step "Done"
cat <<'MSG'
Next:
  • Set your terminal's font to "JetBrainsMono NL Nerd Font".
  • Open a new terminal (so PATH picks up rustup and ~/.local/bin), then run `nvim`.
    Plugins install on the first start; Mason then installs language servers in the
    background (:Mason shows progress). Restart Neovim once it has finished.
MSG
