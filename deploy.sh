#!/usr/bin/env bash

set -euo pipefail

DOTFILES_DIR="$(
  CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
  pwd
)"
DRY_RUN=false
DEPLOY_ALL=true
DEPLOY_VIM=false
DEPLOY_NVIM=false
DEPLOY_TMUX=false
DEPLOY_COPILOT=false

usage() {
  cat <<'EOF'
Usage: ./deploy.sh [--dry-run] [component ...]

Deploy all dotfiles by default. Components can be:
  vim       ~/.vimrc and ~/.vim/autoload/plug.vim
  nvim      ~/.config/nvim
  tmux      ~/.tmux.conf
  copilot   ~/.copilot/providers.json

Existing paths are moved to timestamped .dotfiles-backup files.
EOF
}

run() {
  if "$DRY_RUN"; then
    printf 'DRY RUN:'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

link_file() {
  local source=$1
  local target=$2
  local parent
  parent=$(dirname -- "$target")

  if [[ ! -e "$source" ]]; then
    printf 'error: source does not exist: %s\n' "$source" >&2
    exit 1
  fi

  if [[ "$target" -ef "$source" ]]; then
    printf 'already linked: %s -> %s\n' "$target" "$source"
    return
  fi

  run mkdir -p "$parent"

  if [[ -e "$target" || -L "$target" ]]; then
    local backup="${target}.dotfiles-backup-$(date +%Y%m%d-%H%M%S)-$$"
    printf 'backup: %s -> %s\n' "$target" "$backup"
    run mv -- "$target" "$backup"
  fi

  printf 'link: %s -> %s\n' "$target" "$source"
  run ln -s "$source" "$target"
}

while (($# > 0)); do
  case $1 in
    --dry-run)
      DRY_RUN=true
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    vim)
      DEPLOY_ALL=false
      DEPLOY_VIM=true
      ;;
    nvim)
      DEPLOY_ALL=false
      DEPLOY_NVIM=true
      ;;
    tmux)
      DEPLOY_ALL=false
      DEPLOY_TMUX=true
      ;;
    copilot)
      DEPLOY_ALL=false
      DEPLOY_COPILOT=true
      ;;
    *)
      printf 'error: unknown argument: %s\n\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

if "$DEPLOY_ALL" || "$DEPLOY_VIM"; then
  link_file "$DOTFILES_DIR/vim/vimrc" "$HOME/.vimrc"
  link_file \
    "$DOTFILES_DIR/vim/autoload/plug.vim" \
    "$HOME/.vim/autoload/plug.vim"
fi

if "$DEPLOY_ALL" || "$DEPLOY_NVIM"; then
  link_file "$DOTFILES_DIR/nvim" "$HOME/.config/nvim"
fi

if "$DEPLOY_ALL" || "$DEPLOY_TMUX"; then
  link_file "$DOTFILES_DIR/.tmux.conf" "$HOME/.tmux.conf"
fi

if "$DEPLOY_ALL" || "$DEPLOY_COPILOT"; then
  link_file \
    "$DOTFILES_DIR/copilot/providers.json" \
    "$HOME/.copilot/providers.json"
fi

printf 'Deployment complete.\n'
if "$DEPLOY_ALL" || "$DEPLOY_VIM"; then
  printf 'Run "vim +PlugInstall +qall" to install or update Vim plugins.\n'
fi
