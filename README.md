## My Dotfiles

The repository stores configurations for Vim, Neovim, tmux, and GitHub
Copilot CLI.

Clone it anywhere, then deploy it using a path relative or absolute to the
checkout:

```sh
cd <path-to-dotfiles>
./deploy.sh
```

The script resolves the repository location from its own path, so no machine-
specific paths belong in this repository. It creates symlinks for:

- `vim/vimrc` → `~/.vimrc`
- `vim/autoload/plug.vim` → `~/.vim/autoload/plug.vim`
- `nvim/` → `~/.config/nvim`
- `.tmux.conf` → `~/.tmux.conf`
- `copilot/providers.json` → `~/.copilot/providers.json`

Existing targets are preserved under timestamped `.dotfiles-backup-*` names.
Preview changes first with `./deploy.sh --dry-run`, or deploy selected
components, for example `./deploy.sh vim nvim`.

After deploying Vim, install its plugins with:

```sh
vim +PlugInstall +qall
```

The Copilot provider configuration reads credentials from the environment; it
does not contain API keys. Export the providers you use before starting Copilot
CLI:

```sh
export FIREWORKS_API_KEY="<fireworks-api-key>"
export GEMINI_API_KEY="<gemini-api-key>"
export OPENAI_API_KEY="<openai-api-key>"
```
