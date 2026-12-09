#!/usr/bin/env bash
# Set up a Debian or Ubuntu machine from these dotfiles.
# Check out the dotfiles into $HOME first:
#
#   git clone --bare git@github.com:SamHylamia/dotfiles.git ~/.dotfiles
#   git --git-dir="$HOME/.dotfiles" --work-tree="$HOME" checkout
#   git --git-dir="$HOME/.dotfiles" config status.showUntrackedFiles no
#
# Then run ~/.config/dotfiles/bootstrap.sh.
# Running it again installs only what's missing, at the versions pinned in ~/.config/mise/.
set -euo pipefail

NVIM_REPO=git@github.com:SamHylamia/nvim-config.git
NVIM_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
BASHRC_MARKER="# Load the shared shell config that dotfiles tracks."

log() { printf '\033[1m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[33mwarning: %s\033[0m\n' "$*" >&2; }
die() {
  printf '\033[31merror: %s\033[0m\n' "$*" >&2
  exit 1
}
have() { command -v "$1" >/dev/null 2>&1; }

check_setup() {
  have apt-get || die "This script supports Debian and Ubuntu only."
}

# git-crypt decrypts the private keys in this repo.
install_apt_packages() {
  local missing=()
  for pkg in build-essential git git-crypt curl; do
    dpkg -s "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
  done
  [ ${#missing[@]} -eq 0 ] && return
  if ! have sudo; then
    warn "sudo is missing, so install these apt packages yourself: ${missing[*]}"
    return
  fi
  log "Installing apt packages: ${missing[*]}"
  sudo apt-get update
  sudo apt-get install -y "${missing[@]}"
}

# The installer checks the download's checksum and puts mise in ~/.local/bin.
install_mise() {
  export PATH="$HOME/.local/bin:$PATH"
  have mise && return
  log "Installing mise"
  curl -fsSL https://mise.run | sh
}

# .bashrc differs between machines, so dotfiles doesn't track it.
# It loads the tracked files in ~/.bashrc.d/ instead.
load_bashrc_d() {
  grep -qxF "$BASHRC_MARKER" "$HOME/.bashrc" 2>/dev/null && return
  log "Adding ~/.bashrc.d/ to ~/.bashrc"
  cat >>"$HOME/.bashrc" <<BASHRC

$BASHRC_MARKER
for f in "\$HOME"/.bashrc.d/*.sh; do
  [ -r "\$f" ] && . "\$f"
done
unset f
BASHRC
}

install_tools() {
  log "Installing the tools pinned in ~/.config/mise/"
  mise install
}

install_neovim_config() {
  if [ ! -d "$NVIM_DIR" ]; then
    log "Cloning the Neovim config"
    git clone "$NVIM_REPO" "$NVIM_DIR"
  fi
  "$NVIM_DIR/bootstrap.sh"
}

main() {
  check_setup
  cd "$HOME"
  install_apt_packages
  install_mise
  load_bashrc_d
  install_tools
  install_neovim_config
  log "Done. Open a new shell to load the changes."
}

main "$@"
