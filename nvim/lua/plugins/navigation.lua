return {
  -- Popup of available keys after a short pause
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      spec = {
        { "<leader>f", group = "find" },
        { "<leader>h", group = "harpoon / git hunks" },
        { "<leader>l", group = "lazygit / autoformat" },
        { "<leader>t", group = "trouble" },
        { "gs", group = "surround" },
      },
    },
  },
}
