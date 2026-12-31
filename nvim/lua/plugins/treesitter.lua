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

      -- Text objects: daf, vic, cia ... and ]m / [m to move between functions
      require("nvim-treesitter-textobjects").setup({
        select = { lookahead = true },
        move = { set_jumps = true },
      })

      local objects = {
        af = { "@function.outer", "Around function" },
        ["if"] = { "@function.inner", "Inside function" },
        ac = { "@class.outer", "Around class" },
        ic = { "@class.inner", "Inside class" },
        aa = { "@parameter.outer", "Around argument" },
        ia = { "@parameter.inner", "Inside argument" },
      }
      for lhs, object in pairs(objects) do
        vim.keymap.set({ "x", "o" }, lhs, function()
          require("nvim-treesitter-textobjects.select").select_textobject(object[1], "textobjects")
        end, { desc = object[2] })
      end

      local moves = {
        ["]m"] = { "goto_next_start", "Next function start" },
        ["[m"] = { "goto_previous_start", "Previous function start" },
        ["]M"] = { "goto_next_end", "Next function end" },
        ["[M"] = { "goto_previous_end", "Previous function end" },
      }
      for lhs, move in pairs(moves) do
        vim.keymap.set({ "n", "x", "o" }, lhs, function()
          require("nvim-treesitter-textobjects.move")[move[1]]("@function.outer", "textobjects")
        end, { desc = move[2] })
      end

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
