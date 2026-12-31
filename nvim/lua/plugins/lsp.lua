return {
  -- Mason still handles installing the binaries
  {
    "mason-org/mason.nvim",
    opts = { ui = { border = "rounded" } },
    config = function(_, opts)
      require("mason").setup(opts)

      -- mason-lspconfig only installs servers, so install formatters here
      local registry = require("mason-registry")
      local missing = vim.tbl_filter(function(name)
        return not registry.is_installed(name)
      end, { "prettier", "stylua" })
      if #missing > 0 then
        registry.refresh(function()
          for _, name in ipairs(missing) do
            registry.get_package(name):install()
          end
        end)
      end
    end,
  },

  -- mason-lspconfig still bridges installation, but we skip its handler setup
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = {
        "ts_ls",
        "ruff",
        "basedpyright",
        "rust_analyzer",
        "lua_ls",
        "emmet_ls",
        "clangd",
        "marksman",
        "intelephense",
      },
      -- pyright stays off even if the Mason package is still on disk.
      -- stylua runs through conform, so it isn't needed as a server too.
      automatic_enable = {
        exclude = { "pyright", "stylua" },
      },
    },
  },

  -- nvim-lspconfig is still needed as a plugin (provides configs/defaults)
  -- but we use vim.lsp.config instead of lspconfig[server].setup()
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "mason-org/mason-lspconfig.nvim",
    },
    config = function()
      -- Show the full message under the current line; other lines keep the sign
      vim.diagnostic.config({
        virtual_lines = { current_line = true },
        severity_sort = true,
      })

      local capabilities = require("blink.cmp").get_lsp_capabilities()

      -- Keymaps on LSP attach (unchanged)
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(event)
          local map = vim.keymap.set
          local buf = { buf = event.buf }
          local e = vim.tbl_extend

          map("n", "gd", vim.lsp.buf.definition, e("force", buf, { desc = "Go to definition" }))
          map("n", "gD", vim.lsp.buf.declaration, e("force", buf, { desc = "Go to declaration" }))
          map("n", "gr", vim.lsp.buf.references, e("force", buf, { desc = "References", nowait = true }))
          map("n", "gi", vim.lsp.buf.implementation, e("force", buf, { desc = "Implementation" }))
          map("n", "K", function()
            local found = false

            for _, win in ipairs(vim.api.nvim_list_wins()) do
              local config = vim.api.nvim_win_get_config(win)
              if config.relative ~= "" then
                vim.api.nvim_win_close(win, false)
                found = true
              end
            end

            if not found then
              vim.lsp.buf.hover()
            end
          end, e("force", buf, { desc = "Toggle hover docs" }))
          map("n", "<leader>rn", vim.lsp.buf.rename, e("force", buf, { desc = "Rename symbol" }))
          map("n", "<leader>ca", vim.lsp.buf.code_action, e("force", buf, { desc = "Code action" }))
          map("n", "<leader>e", vim.diagnostic.open_float, e("force", buf, { desc = "Show diagnostic" }))
          map("n", "[d", function()
            vim.diagnostic.jump({ count = -1 })
          end, e("force", buf, { desc = "Prev diagnostic" }))
          map("n", "]d", function()
            vim.diagnostic.jump({ count = 1 })
          end, e("force", buf, { desc = "Next diagnostic" }))
        end,
      })

      -- ── New API: vim.lsp.config ─────────────────────────────────────
      -- This replaces lspconfig[server].setup(). Each call registers
      -- the config globally; vim.lsp.enable() activates it.

      vim.lsp.config("clangd", {
        capabilities = capabilities,
      })

      vim.lsp.config("ts_ls", {
        capabilities = capabilities,
      })

      vim.lsp.config("basedpyright", {
        capabilities = capabilities,
        settings = {
          basedpyright = {
            analysis = { diagnosticMode = "openFilesOnly" },
          },
        },
        -- Use the project's own .venv, wherever nvim was started from
        on_init = function(client)
          local python = (client.root_dir or vim.fn.getcwd()) .. "/.venv/bin/python"
          if vim.fn.executable(python) == 1 then
            client.settings = vim.tbl_deep_extend("force", client.settings or {}, {
              python = { pythonPath = python },
            })
          end
        end,
      })
      vim.lsp.config("rust_analyzer", {
        capabilities = capabilities,
      })

      vim.lsp.config("lua_ls", {
        capabilities = capabilities,
        settings = {
          Lua = {
            diagnostics = { globals = { "vim" } },
            workspace = {
              -- tell lua_ls to only look at nvim runtime files, not your whole home dir
              library = vim.api.nvim_get_runtime_file("", true),
              checkThirdParty = false, -- stops the "do you want to configure?" prompt
            },
            telemetry = { enable = false },
          },
        },
      })

      vim.lsp.config("emmet_ls", {
        capabilities = capabilities,
        filetypes = { "html", "css", "tsx", "jsx", "typescriptreact", "javascriptreact" },
      })

      -- Enable all configured servers
      vim.lsp.enable({
        "clangd",
        "gdscript",
        "ts_ls",
        "basedpyright",
        "ruff",
        "rust_analyzer",
        "lua_ls",
        "emmet_ls",
        "marksman",
        "intelephense",
      })
    end,
  },

  -- Not under <leader>x: that is save-and-quit, and a slow second key would fire it
  {
    "folke/trouble.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      { "<leader>tt", "<cmd>Trouble diagnostics toggle<cr>",              desc = "Trouble: project diagnostics" },
      { "<leader>tb", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Trouble: buffer diagnostics" },
    },
    opts = {},
  },
}
