return {
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      local harpoon = require("harpoon")
      harpoon:setup()

      local map = vim.keymap.set

      -- Add current file to harpoon list
      map("n", "<leader>ha", function()
        harpoon:list():add()
      end, { desc = "Harpoon: add file" })
      -- Open the harpoon menu
      map("n", "<leader>hh", function()
        harpoon.ui:toggle_quick_menu(harpoon:list())
      end, { desc = "Harpoon: menu" })

      -- Jump to pinned files 1-4 (the core speed boost)
      map("n", "<leader>1", function()
        harpoon:list():select(1)
      end, { desc = "Harpoon file 1" })
      map("n", "<leader>2", function()
        harpoon:list():select(2)
      end, { desc = "Harpoon file 2" })
      map("n", "<leader>3", function()
        harpoon:list():select(3)
      end, { desc = "Harpoon file 3" })
      map("n", "<leader>4", function()
        harpoon:list():select(4)
      end, { desc = "Harpoon file 4" })
    end,
  },
}
