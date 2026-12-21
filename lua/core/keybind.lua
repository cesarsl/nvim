local dgn = vim.diagnostic
local map = vim.keymap.set

local opts = { silent = true }

-- Window navigation
map('n', '<C-h>', '<C-w>h', opts)
map('n', '<C-j>', '<C-w>j', opts)
map('n', '<C-k>', '<C-w>k', opts)
map('n', '<C-l>', '<C-w>l', opts)

-- Buffers
map('n', '<S-l>', '<Cmd>bnext<CR>', opts)
map('n', '<S-h>', '<Cmd>bprevious<CR>', opts)
map('n', '<Leader>bd', '<Cmd>bdelete<CR>', { silent = true, desc = 'Delete buffer' })
map('n', '<Leader>bs', '<Cmd>write<CR>', { silent = true, desc = 'Save buffer' })

-- Insert escape
map('i', 'jk', '<Esc>', opts)

-- Stay in visual mode when indenting
map('v', '<', '<gv', opts)
map('v', '>', '>gv', opts)

-- Move lines
map('n', '<A-j>', '<Cmd>m .+1<CR>==', opts)
map('n', '<A-k>', '<Cmd>m .-2<CR>==', opts)

-- Fuzzy finder (fzf-lua)
map('n', '<Leader>ff', function() require('fzf-lua').files() end, { silent = true, desc = 'Find files' })
map('n', '<Leader>fg', function() require('fzf-lua').live_grep() end, { silent = true, desc = 'Live grep' })
map('n', '<Leader>fb', function() require('fzf-lua').buffers() end, { silent = true, desc = 'Buffers' })
map('n', '<Leader>fh', function() require('fzf-lua').help_tags() end, { silent = true, desc = 'Help tags' })

-- LSP & diagnostics ([d, ]d, K, grn, gra, grr, gri, grt, gO are built-in in 0.11+)
map('n', '<Leader>f', function() require('conform').format({ async = true, lsp_format = 'fallback' }) end, { silent = true, desc = 'Format buffer' })
map('n', '<Leader>e', dgn.open_float, { silent = true, desc = 'Open diagnostic float' })
map('n', '<Leader>q', dgn.setloclist, { silent = true, desc = 'Open diagnostic loclist' })
