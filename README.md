# Neovim Personal Setup

I've been refining this config for a while. I've enjoyed Lua ever since writing World of
Warcraft add-ons years ago, though that's a story for another time. Neovim is my daily
editor, kept minimal and shaped into an IDE with built-in features and a small set of
plugins. To me, coding is a craft, and the right tools are the ones that feel natural in
your hands, like a painter choosing brushes and colors to fit their style.

## Stack (Neovim 0.13)

- **Plugins**: built-in `vim.pack` (`nvim-pack-lock.json`)
  - `mini.nvim` (`ai`, `clue`, `diff`, `icons`, `pick`, `statusline`, `surround`, `tabline`), `conform.nvim`, `nvim-lspconfig`, `nvim-treesitter`
- **Theme**: [Bruma Dark](https://github.com/cesarsl/bruma) (loaded from `~/Projects/github.com/cesarsl/bruma/nvim`)
- **LSP**: native `vim.lsp.config` / `vim.lsp.enable` + built-in `vim.lsp.completion` (`autotrigger = true`)
  - `bashls`, `cssls`, `dockerls`, `docker_compose_language_service`, `gopls`, `jsonls`, `lua_ls`, `pyright`, `svelte`, `tsc`, `yamlls`
- **Treesitter**: native `vim.treesitter.start()` with `nvim-treesitter` managing parsers and queries
- **Key defaults**: `<Space>` leader, `<C-h/j/k/l>` window navigation, `jk` insert escape, `<S-h>` / `<S-l>` buffer switching, `<Leader>bd` / `<Leader>bs`, format-on-save per attached LSP buffer

## Setup

```bash
ln -s ~/Projects/github.com/cesarsl/nvim ~/.config/nvim
```

Run `nvim` once to install plugins via `vim.pack` and compile Treesitter parsers.
