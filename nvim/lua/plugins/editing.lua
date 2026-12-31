return {
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    ---@type Flash.Config
    opts = {},
    keys = {
      { "s",     mode = { "n", "x", "o" }, function() require("flash").jump() end,              desc = "Flash" },
      { "S",     mode = { "n", "x", "o" }, function() require("flash").treesitter() end,        desc = "Flash Treesitter" },
      { "r",     mode = "o",               function() require("flash").remote() end,            desc = "Remote Flash" },
      { "R",     mode = { "o", "x" },      function() require("flash").treesitter_search() end, desc = "Treesitter Search" },
      { "<c-s>", mode = { "c" },           function() require("flash").toggle() end,            desc = "Toggle Flash Search" },
    },
  },
  -- Auto close brackets and quotes
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = { check_ts = true }, -- use treesitter to be smarter about context
  },

  -- Surround text objects: cs"' changes "hello" to 'hello', ysiw) wraps word in ()
  {
    "nvim-mini/mini.surround",
    version = "*",
    opts = {
      mappings = {
        add = "gsa", -- add surrounding
        delete = "gsd", -- delete surrounding
        replace = "gsr", -- replace surrounding
        find = "gsf",
        find_left = "gsF",
        highlight = "gsh",
      },
    },
  },

  -- File explorer (edits like a buffer — mv, rm, cp with vim motions)
  {
    "stevearc/oil.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    cmd = "Oil",
    opts = {
      default_file_explorer = true,
      view_options = { show_hidden = true },
      keymaps = {
        -- Leave C-h/C-l for window movement
        ["<C-h>"] = false,
        ["<C-l>"] = false,
        -- C-s also splits vertically, but tmux needs it pressed twice
        ["<leader>v"] = { "actions.select", opts = { vertical = true }, desc = "Open in vertical split" },
        ["<leader>s"] = { "actions.select", opts = { horizontal = true }, desc = "Open in horizontal split" },
        ["<leader>r"] = { "actions.refresh", desc = "Refresh listing" },
      },
    },
    keys = {
      { "-", "<cmd>Oil<cr>", desc = "Open Oil (file explorer)" },
    },
  },

  -- Better formatting
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    keys = {
      {
        "<leader>ld",
        function()
          vim.b.disable_autoformat = not vim.b.disable_autoformat
          local state = vim.b.disable_autoformat and "off" or "on"
          vim.notify("Autoformat " .. state .. " for this buffer")
        end,
        desc = "Toggle autoformat for current buffer",
      },
    },
    opts = {
      format_on_save = function(bufnr)
        if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
          return
        end
        -- No PHP formatter is configured, and the LSP fallback would restyle
        -- whole legacy files on save.
        if vim.bo[bufnr].filetype == "php" then
          return
        end
        return {
          timeout_ms = 1000,
          lsp_format = "fallback", -- fall back to LSP formatter if no conform formatter
        }
      end,
      formatters_by_ft = {
        javascript = { "prettier" },
        javascriptreact = { "prettier" },
        typescript = { "prettier" },
        typescriptreact = { "prettier" },
        html = { "prettier" },
        css = { "prettier" },
        json = { "prettier" },
        python = { "ruff_organize_imports", "ruff_format" },
        c = { "clang_format" },
        cpp = { "clang_format" },
        go = { "gofmt" },
        rust = { "rustfmt" },
        lua = { "stylua" },
      },
    },
  },
}
