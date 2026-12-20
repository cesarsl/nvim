# NeoVim Personal Setup

I've been experimenting with this for a while now. I’ve always enjoyed Lua scripting,
dating back to my days of creating World of Warcraft add-ons, though that’s a story for
another time. NeoVim has become my go-to text editor, transformed into a full-fledged
IDE through plugins, and it’s what I rely on for my daily work. To me, coding is like a
craft, where the tools you choose, just like a painter carefully selecting brushes and
colors to suit their style, are the ones that make you feel the most at ease.

## Stack (Neovim 0.13)

- **Plugins**: built-in `vim.pack` (`nvim-pack-lock.json`)
  - `lualine.nvim`, `bufferline.nvim`, `gitsigns.nvim`, `nvim-lspconfig`, `nvim-treesitter`
- **Theme**: [Bruma Dark](https://github.com/cesarsl/bruma) (loaded from `~/Projects/github.com/cesarsl/bruma/nvim`)
- **LSP**: native `vim.lsp.config` / `vim.lsp.enable` + built-in `vim.lsp.completion` (`autotrigger = true`)
  - `bashls`, `cssls`, `dockerls`, `docker_compose_language_service`, `gopls`, `jsonls`, `lua_ls`, `pyright`, `ts_ls`, `yamlls`
- **Treesitter**: native `vim.treesitter.start()` with `nvim-treesitter` managing parsers and queries
- **Key defaults**: `<Space>` leader, `<C-h/j/k/l>` window navigation, `jk` insert escape, `<S-h>` / `<S-l>` buffer switching, `<Leader>bd` / `<Leader>bs`, format-on-save per attached LSP buffer

## Setup

```bash
ln -s ~/Projects/github.com/cesarsl/nvim ~/.config/nvim
```

Run `nvim` once to install plugins via `vim.pack` and compile Treesitter parsers.
