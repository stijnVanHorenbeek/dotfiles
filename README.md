# dotfiles

Neovim config lives in `nvim/`.

Safe test app:

```sh
ln -sfn /Users/stijn/repositories/personal/dotfiles/nvim ~/.config/nvim-next
NVIM_APPNAME=nvim-next nvim
```

Default switch happens only after `nvim-next` smoke tests pass.

Required tools:

```sh
brew install neovim tree-sitter-cli stylua
```
