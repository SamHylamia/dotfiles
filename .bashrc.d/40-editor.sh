# Use Neovim as the editor and man page viewer where it's installed.
# Machines without it keep their defaults.
if command -v nvim >/dev/null 2>&1; then
  export EDITOR=nvim
  export VISUAL=nvim
  export MANPAGER='nvim +Man!'
fi
