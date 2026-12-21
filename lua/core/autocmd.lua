local api = vim.api

local ui_group = api.nvim_create_augroup('UserUI', { clear = true })

api.nvim_create_autocmd('ColorScheme', {
  group = ui_group,
  callback = function()
    api.nvim_set_hl(0, 'Normal', { bg = 'NONE' })
    api.nvim_set_hl(0, 'SignColumn', { bg = 'NONE' })
  end,
})

api.nvim_create_autocmd('TermOpen', {
  group = ui_group,
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.opt_local.signcolumn = 'no'
  end,
})

local ft_group = api.nvim_create_augroup('UserFileType', { clear = true })

api.nvim_create_autocmd('FileType', {
  group = ft_group,
  callback = function(args)
    vim.opt_local.formatoptions:remove({ 'c', 'r', 'o' })
    pcall(vim.treesitter.start, args.buf)
  end,
})

local yank_group = api.nvim_create_augroup('UserYank', { clear = true })

api.nvim_create_autocmd('TextYankPost', {
  group = yank_group,
  callback = function()
    vim.hl.on_yank()
  end,
})
