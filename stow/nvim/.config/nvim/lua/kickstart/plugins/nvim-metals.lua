-- Scala LSP support
return {
  {
    'scalameta/nvim-metals',
    enabled = vim.g.vscode == nil,
    dependencies = {
      { 'j-hui/fidget.nvim' },
      {
        'mfussenegger/nvim-dap',
        config = function(_, _)
          local dap = require 'dap'

          dap.configurations.scala = {
            {
              type = 'scala',
              request = 'launch',
              name = 'RunOrTest',
              metals = {
                runType = 'runOrTestFile',
              },
            },
            {
              type = 'scala',
              request = 'launch',
              name = 'Test Target',
              metals = {
                runType = 'testTarget',
              },
            },
          }
        end,
      },
    },
    ft = { 'scala', 'sbt', 'java' },
    keys = {
      {
        '<leader>cW',
        function()
          require('metals').hover_worksheet()
        end,
        desc = 'Metals Worksheet',
      },
      {
        '<leader>cM',
        function()
          require('telescope').extensions.metals.commands()
        end,
        desc = 'Telescope Metals Commands',
      },
    },
    opts = function()
      local metals_config = require('metals').bare_config()

      -- Custom save behavior for Scala files
      vim.keymap.set({ 'n', 'v' }, '<C-s>', '<Esc>:update<CR>:MetalsCompileCascade<CR>', { desc = 'Save', silent = true })
      vim.keymap.set('i', '<C-s>', '<Esc>:update<CR>:MetalsCompileCascade<CR>a', { desc = 'Save', silent = true })

      metals_config.settings = {
        autoImportBuilds = 'all',
        defaultBspToBuildTool = true,
        startMcpServer = vim.g.vscode == nil,
        mcpClient = 'claude',
        showImplicitArguments = true,
        showImplicitConversionsAndClasses = true,
        showInferredType = true,
        excludedPackages = {
          'akka.actor.typed.javadsl',
          'com.github.swagger.akka.javadsl',
        },
        inlayHints = {
          byNameParameters = { enable = true },
          closingLabels = { enable = true },
          hintsInPatternMatch = { enable = true },
          hintsXRayMode = { enable = true },
          implicitArguments = { enable = true },
          implicitConversions = { enable = true },
          inferredTypes = { enable = true },
          namedParameters = { enable = true },
          typeParameters = { enable = true },
        },
        testUserInterface = 'Test Explorer',
      }

      metals_config.init_options.statusBarProvider = 'off'
      metals_config.capabilities = vim.lsp.protocol.make_client_capabilities()

      metals_config.on_attach = function(client, bufnr)
        require('metals').setup_dap()
        vim.lsp.completion.enable(true, client.id, bufnr, { autotrigger = true })
      end

      return metals_config
    end,
    config = function(self, metals_config)
      local nvim_metals_group = vim.api.nvim_create_augroup('nvim-metals', { clear = true })
      vim.api.nvim_create_autocmd('FileType', {
        pattern = self.ft,
        callback = function()
          vim.schedule(function()
            require('metals').initialize_or_attach(metals_config)
          end)
        end,
        group = nvim_metals_group,
      })

      -- Metals highlights SQL identifiers inside sql"..." strings as plain `variable`
      -- tokens, which look like mutable vars. Recolor the ones that sit in string
      -- text (not inside a ${...} splice) like immutable values.
      vim.api.nvim_set_hl(0, '@lsp.typemod.variable.inString', { link = '@lsp.mod.readonly', default = true })
      vim.api.nvim_create_autocmd('LspTokenUpdate', {
        group = nvim_metals_group,
        callback = function(args)
          local token = args.data.token
          if token.type ~= 'variable' or token.modifiers.readonly then
            return
          end
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if not client or client.name ~= 'metals' then
            return
          end
          local ok, node = pcall(vim.treesitter.get_node, { bufnr = args.buf, pos = { token.line, token.start_col } })
          while ok and node do
            local type = node:type()
            if type == 'interpolation' then
              return
            elseif type == 'interpolated_string' or type == 'string' then
              vim.lsp.semantic_tokens.highlight_token(token, args.buf, args.data.client_id, '@lsp.typemod.variable.inString')
              return
            end
            node = node:parent()
          end
        end,
      })
    end,
  },
}
