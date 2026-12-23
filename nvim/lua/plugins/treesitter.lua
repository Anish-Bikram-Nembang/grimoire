return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    lazy = false,
    priority = 100,
    dependencies = {
      "nvim-treesitter/nvim-treesitter-textobjects",
    },
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup()

      local parsers = {
        "c",
        "cpp",
        "c_sharp",
        "javascript",
        "typescript",
        "tsx",
        "python",
        "go",
        "rust",
        "lua",
        "html",
        "css",
        "json",
        "yaml",
        "markdown",
        "markdown_inline",
        "bash",
        "dockerfile",
        "latex",
      }
      ts.install(parsers)

      local available

      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          local buf = args.buf
          local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
          if not lang then
            return
          end

          local function start()
            if not vim.api.nvim_buf_is_valid(buf) then
              return
            end
            if vim.treesitter.language.add(lang) then
              vim.treesitter.start(buf, lang)
              vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
          end

          if vim.treesitter.language.add(lang) then
            start()
            return
          end

          available = available or ts.get_available()
          if vim.tbl_contains(available, lang) then
            ts.install(lang):await(function(err)
              if not err then
                vim.schedule(start)
              end
            end)
          end
        end,
      })
    end,
  },
}
