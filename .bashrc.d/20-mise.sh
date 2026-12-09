# mise puts the tools pinned in ~/.config/mise/ on PATH in every directory.
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate bash)"
fi
