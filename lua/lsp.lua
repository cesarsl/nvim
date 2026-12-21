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

-- Schema validation/completion for yamlls
lsp.config('yamlls', {
  settings = {
    yaml = {
      schemas = {
        kubernetes = {
          'k8s.yml',
          'k8s.yaml',
          'k8s-*.{yml,yaml}',
          '*.k8s.{yml,yaml}',
          'k8s/**/*.{yml,yaml}',
          '*/k8s/**/*.{yml,yaml}',
        },
        ['https://json.schemastore.org/github-workflow.json'] = '.github/workflows/*.{yml,yaml}',
        ['https://json.schemastore.org/dependabot-2.0.json'] = '.github/dependabot.{yml,yaml}',
        ['https://gitlab.com/gitlab-org/gitlab/-/raw/master/app/assets/javascripts/editor/schema/ci.json'] = '.gitlab-ci.{yml,yaml}',
        ['https://json.schemastore.org/pre-commit-config.json'] = '.pre-commit-config.{yml,yaml}',
      },
    },
  },
})

-- Schema validation/completion for jsonls
lsp.config('jsonls', {
  init_options = {
    provideFormatter = true,
    handledSchemaProtocols = { 'file', 'http', 'https' },
  },
  settings = {
    json = {
      validate = { enable = true },
      schemas = {
        {
          fileMatch = { 'package.json' },
          url = 'https://json.schemastore.org/package.json',
        },
        {
          fileMatch = { 'tsconfig.json', 'tsconfig.*.json' },
          url = 'https://json.schemastore.org/tsconfig.json',
        },
        {
          fileMatch = { '.luarc.json', '.luarc.jsonc' },
          url = 'https://raw.githubusercontent.com/LuaLS/vscode-lua/master/setting/schema.json',
        },
        {
          fileMatch = { '.prettierrc', '.prettierrc.json' },
          url = 'https://json.schemastore.org/prettierrc.json',
        },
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
  'clangd',
  'cssls',
  'dockerls',
  'docker_compose_language_service',
  'gopls',
  'jsonls',
  'lua_ls',
  'pyright',
  'rust_analyzer',
  'svelte',
  'tsc',
  'yamlls',
})

-- Native completion per attached buffer (formatting is handled by conform.nvim)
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
  end,
})
