-- Bruma local colorscheme
local bruma_path = vim.fn.expand('~/Projects/github.com/cesarsl/bruma/nvim')
if vim.uv.fs_stat(bruma_path) then
  vim.opt.rtp:prepend(bruma_path)
  vim.cmd.colorscheme('bruma-dark')
end

-- Bruma Dark highlights for mini.statusline and mini.tabline
local function apply_bruma_mini_hl()
  local hl = vim.api.nvim_set_hl
  hl(0, 'MiniStatuslineModeNormal', { fg = '#1b1b1b', bg = '#84a5c1', bold = true })
  hl(0, 'MiniStatuslineModeInsert', { fg = '#1b1b1b', bg = '#b5bd68', bold = true })
  hl(0, 'MiniStatuslineModeVisual', { fg = '#1b1b1b', bg = '#b597be', bold = true })
  hl(0, 'MiniStatuslineModeReplace', { fg = '#1b1b1b', bg = '#ec8281', bold = true })
  hl(0, 'MiniStatuslineModeCommand', { fg = '#1b1b1b', bg = '#f0c674', bold = true })
  hl(0, 'MiniStatuslineModeOther', { fg = '#1b1b1b', bg = '#7baea7', bold = true })
  hl(0, 'MiniStatuslineDevinfo', { fg = '#e1e1e1', bg = '#363636' })
  hl(0, 'MiniStatuslineFilename', { fg = '#94a3a5', bg = '#1b1b1b' })
  hl(0, 'MiniStatuslineFileinfo', { fg = '#e1e1e1', bg = '#363636' })
  hl(0, 'MiniStatuslineInactive', { fg = '#94a3a5', bg = '#141414' })

  hl(0, 'MiniTablineFill', { bg = 'NONE' })
  hl(0, 'MiniTablineHidden', { fg = '#94a3a5', bg = '#1b1b1b' })
  hl(0, 'MiniTablineVisible', { fg = '#94a3a5', bg = '#1b1b1b' })
  hl(0, 'MiniTablineCurrent', { fg = '#e1e1e1', bg = '#2e2e2e', bold = true })
  hl(0, 'MiniTablineModifiedHidden', { fg = '#f0c674', bg = '#1b1b1b' })
  hl(0, 'MiniTablineModifiedVisible', { fg = '#f0c674', bg = '#1b1b1b' })
  hl(0, 'MiniTablineModifiedCurrent', { fg = '#f0c674', bg = '#2e2e2e', bold = true })
  hl(0, 'MiniTablineTabpagesection', { fg = '#1b1b1b', bg = '#84a5c1', bold = true })
end

apply_bruma_mini_hl()
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('BrumaMini', { clear = true }),
  callback = apply_bruma_mini_hl,
})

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
  'https://github.com/nvim-mini/mini.nvim',
  'https://github.com/stevearc/conform.nvim',
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/nvim-treesitter/nvim-treesitter',
})

-- mini.nvim modules
require('mini.icons').setup()
require('mini.ai').setup()
require('mini.surround').setup()
require('mini.diff').setup()
local ministatusline = require('mini.statusline')
ministatusline.setup({
  use_icons = true,
  content = {
    active = function()
      local mode, mode_hl = ministatusline.section_mode({ trunc_width = 9999 })
      local git           = ministatusline.section_git({ trunc_width = 40 })
      local diff          = ministatusline.section_diff({ trunc_width = 75 })
      local diagnostics   = ministatusline.section_diagnostics({ trunc_width = 75 })
      local lsp           = ministatusline.section_lsp({ trunc_width = 75 })
      local filename      = ministatusline.section_filename({ trunc_width = 140 })
      local fileinfo      = ministatusline.section_fileinfo({ trunc_width = 120 })
      local location      = ministatusline.section_location({ trunc_width = 75 })
      local search        = ministatusline.section_searchcount({ trunc_width = 75 })

      return ministatusline.combine_groups({
        { hl = mode_hl,                  strings = { mode } },
        { hl = 'MiniStatuslineDevinfo',  strings = { git, diff, diagnostics, lsp } },
        '%<',
        { hl = 'MiniStatuslineFilename', strings = { filename } },
        '%=',
        { hl = 'MiniStatuslineFileinfo', strings = { fileinfo } },
        { hl = mode_hl,                  strings = { search, location } },
      })
    end,
  },
})

require('mini.tabline').setup({
  show_icons = true,
  tabpage_section = 'right',
})
require('mini.pick').setup({
  window = {
    config = {
      border = 'rounded',
    },
  },
})

local miniclue = require('mini.clue')
miniclue.setup({
  triggers = {
    { mode = 'n', keys = '<Leader>' },
    { mode = 'x', keys = '<Leader>' },
    { mode = 'n', keys = 'g' },
    { mode = 'x', keys = 'g' },
    { mode = 'n', keys = '<C-w>' },
    { mode = 'n', keys = '[' },
    { mode = 'n', keys = ']' },
    { mode = 'n', keys = 'z' },
    { mode = 'x', keys = 'z' },
    { mode = 'i', keys = '<C-x>' },
  },
  clues = {
    miniclue.gen_clues.g(),
    miniclue.gen_clues.windows(),
    miniclue.gen_clues.square_brackets(),
    miniclue.gen_clues.z(),
    miniclue.gen_clues.builtin_completion(),
    { mode = 'n', keys = '<Leader>b', desc = '+Buffers' },
    { mode = 'n', keys = '<Leader>c', desc = '+Code' },
    { mode = 'n', keys = '<Leader>f', desc = '+Find' },
  },
})

-- Formatting (falls back to LSP when no CLI formatter is installed)
require('conform').setup({
  formatters_by_ft = {
    c = { 'clang-format' },
    cpp = { 'clang-format' },
    go = { 'gofmt' },
    lua = { 'stylua' },
    python = { 'ruff_format' },
    rust = { 'rustfmt' },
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
    'c',
    'cmake',
    'cpp',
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
    'rust',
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
