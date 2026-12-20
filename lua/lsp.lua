local api = vim.api
local lsp = vim.lsp

-- Diagnostic signs with Nerd Font icons
vim.diagnostic.config({
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = '',
      [vim.diagnostic.severity.WARN] = '',
      [vim.diagnostic.severity.INFO] = '',
      [vim.diagnostic.severity.HINT] = '',
    },
  },
})

-- Custom server config for lua_ls (single-file safe)
lsp.config('lua_ls', {
  on_init = function(client)
    local folders = client.workspace_folders
    if folders and folders[1] then
      local path = folders[1].name
      if vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc') then
        return
      end
    end

    client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua or {}, {
      runtime = {
        version = 'LuaJIT',
      },
      workspace = {
        checkThirdParty = false,
        library = {
          vim.env.VIMRUNTIME,
        },
      },
    })
  end,
  settings = {
    Lua = {
      diagnostics = {
        globals = { 'vim' },
      },
    },
  },
})

-- Register docker-compose filetype so docker_compose_language_service attaches
vim.filetype.add({
  filename = {
    ['docker-compose.yml'] = 'yaml.docker-compose',
    ['docker-compose.yaml'] = 'yaml.docker-compose',
    ['compose.yml'] = 'yaml.docker-compose',
    ['compose.yaml'] = 'yaml.docker-compose',
  },
  pattern = {
    ['docker%-compose%.%a+%.ya?ml'] = 'yaml.docker-compose',
    ['compose%.%a+%.ya?ml'] = 'yaml.docker-compose',
  },
})

-- Enable language servers (requires binaries installed on PATH)
lsp.enable({
  'bashls',
  'cssls',
  'dockerls',
  'docker_compose_language_service',
  'gopls',
  'jsonls',
  'lua_ls',
  'pyright',
  'ts_ls',
  'yamlls',
})

-- Native completion + format-on-save per attached buffer
local lsp_group = api.nvim_create_augroup('UserLsp', { clear = true })

api.nvim_create_autocmd('LspAttach', {
  group = lsp_group,
  callback = function(args)
    local client = lsp.get_client_by_id(args.data.client_id)
    if not client then
      return
    end

    if client:supports_method('textDocument/completion') then
      lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
    end

    if client:supports_method('textDocument/formatting') then
      api.nvim_create_autocmd('BufWritePre', {
        group = api.nvim_create_augroup('UserLspFormat_' .. args.buf, { clear = true }),
        buffer = args.buf,
        callback = function()
          lsp.buf.format({ bufnr = args.buf, id = client.id })
        end,
      })
    end
  end,
})
