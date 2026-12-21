-- Bruma local colorscheme
local bruma_path = vim.fn.expand('~/Projects/github.com/cesarsl/bruma/nvim')
if vim.uv.fs_stat(bruma_path) then
  vim.opt.rtp:prepend(bruma_path)
  vim.cmd.colorscheme('bruma-dark')
end

-- Run :TSUpdate when nvim-treesitter is installed or updated
vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == 'nvim-treesitter' and (kind == 'install' or kind == 'update') then
      if not ev.data.active then
        vim.cmd.packadd('nvim-treesitter')
      end
      vim.cmd('TSUpdate')
    end
  end,
})

vim.pack.add({
  'https://github.com/nvim-lualine/lualine.nvim',
  'https://github.com/akinsho/bufferline.nvim',
  'https://github.com/lewis6991/gitsigns.nvim',
  'https://github.com/ibhagwan/fzf-lua',
  'https://github.com/stevearc/conform.nvim',
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/nvim-treesitter/nvim-treesitter',
})

-- Lualine (Bruma Dark palette)
local bruma_lualine = {
  normal = {
    a = { bg = '#84a5c1', fg = '#1b1b1b', gui = 'bold' },
    b = { bg = '#363636', fg = '#e1e1e1' },
    c = { bg = '#1b1b1b', fg = '#94a3a5' },
  },
  insert = {
    a = { bg = '#b5bd68', fg = '#1b1b1b', gui = 'bold' },
    b = { bg = '#363636', fg = '#e1e1e1' },
    c = { bg = '#1b1b1b', fg = '#94a3a5' },
  },
  visual = {
    a = { bg = '#b597be', fg = '#1b1b1b', gui = 'bold' },
    b = { bg = '#363636', fg = '#e1e1e1' },
    c = { bg = '#1b1b1b', fg = '#94a3a5' },
  },
  replace = {
    a = { bg = '#ec8281', fg = '#1b1b1b', gui = 'bold' },
    b = { bg = '#363636', fg = '#e1e1e1' },
    c = { bg = '#1b1b1b', fg = '#94a3a5' },
  },
  command = {
    a = { bg = '#f0c674', fg = '#1b1b1b', gui = 'bold' },
    b = { bg = '#363636', fg = '#e1e1e1' },
    c = { bg = '#1b1b1b', fg = '#94a3a5' },
  },
  inactive = {
    a = { bg = '#1b1b1b', fg = '#94a3a5' },
    b = { bg = '#1b1b1b', fg = '#94a3a5' },
    c = { bg = '#141414', fg = '#94a3a5' },
  },
}

require('lualine').setup({
  options = {
    theme = bruma_lualine,
  },
})

-- Bufferline (Bruma Dark palette)
local bufferline = require('bufferline')
local bl_bg = '#141414'
local bl_inactive = '#1b1b1b'
local bl_active = '#2e2e2e'
local bl_fg = '#e1e1e1'
local bl_muted = '#94a3a5'

bufferline.setup({
  options = {
    style_preset = {
      bufferline.style_preset.no_italic,
    },
    separator_style = 'slant',
    themeable = true,
    indicator = {
      style = 'none',
    },
    modified_icon = '●',
    close_icon = '',
    left_trunc_marker = '',
    right_trunc_marker = '',
    show_buffer_icons = false,
  },
  highlights = {
    fill = { bg = bl_bg },
    background = { fg = bl_muted, bg = bl_inactive },
    buffer_visible = { fg = bl_muted, bg = bl_inactive },
    buffer_selected = { fg = bl_fg, bg = bl_active, bold = true },
    close_button = { fg = bl_muted, bg = bl_inactive },
    close_button_visible = { fg = bl_muted, bg = bl_inactive },
    close_button_selected = { fg = bl_fg, bg = bl_active },
    modified = { fg = '#f0c674', bg = bl_inactive },
    modified_visible = { fg = '#f0c674', bg = bl_inactive },
    modified_selected = { fg = '#f0c674', bg = bl_active },
    separator = { fg = bl_bg, bg = bl_inactive },
    separator_visible = { fg = bl_bg, bg = bl_inactive },
    separator_selected = { fg = bl_bg, bg = bl_active },
    tab = { fg = bl_muted, bg = bl_inactive },
    tab_selected = { fg = bl_fg, bg = bl_active, bold = true },
    tab_separator = { fg = bl_bg, bg = bl_inactive },
    tab_separator_selected = { fg = bl_bg, bg = bl_active },
    tab_close = { fg = bl_muted, bg = bl_bg },
    trunc_marker = { fg = bl_muted, bg = bl_bg },
  },
})

-- Gitsigns
require('gitsigns').setup()

-- Fuzzy finder (uses installed fzf + rg)
require('fzf-lua').setup({
  winopts = {
    border = 'rounded',
  },
})

-- Formatting (falls back to LSP when no CLI formatter is installed)
require('conform').setup({
  formatters_by_ft = {
    go = { 'gofmt' },
    lua = { 'stylua' },
    python = { 'ruff_format' },
    sh = { 'shfmt' },
    bash = { 'shfmt' },
    javascript = { 'prettierd', 'prettier', stop_after_first = true },
    javascriptreact = { 'prettierd', 'prettier', stop_after_first = true },
    typescript = { 'prettierd', 'prettier', stop_after_first = true },
    typescriptreact = { 'prettierd', 'prettier', stop_after_first = true },
    css = { 'prettierd', 'prettier', stop_after_first = true },
    json = { 'prettierd', 'prettier', stop_after_first = true },
    svelte = { 'prettierd', 'prettier', stop_after_first = true },
    yaml = { 'prettierd', 'prettier', stop_after_first = true },
  },
  default_format_opts = {
    lsp_format = 'fallback',
  },
  format_on_save = {
    timeout_ms = 500,
    lsp_format = 'fallback',
  },
})

-- Treesitter parsers (highlighting is started natively in lua/core/autocmd.lua)
local ok_ts, ts = pcall(require, 'nvim-treesitter')
if ok_ts and ts.install then
  ts.install({
    'bash',
    'css',
    'diff',
    'dockerfile',
    'git_config',
    'git_rebase',
    'go',
    'gotmpl',
    'html',
    'javascript',
    'jq',
    'json',
    'lua',
    'make',
    'markdown',
    'markdown_inline',
    'python',
    'regex',
    'sql',
    'svelte',
    'toml',
    'tsx',
    'typescript',
    'vim',
    'vimdoc',
    'yaml',
  })
end
