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

  -- Alt+arrows cross nvim splits and tmux panes (tmux half is in tmux.conf).
  -- Not C-h/j/k/l: tmux would take C-k and C-l away from zsh's emacs keys.
  {
    "christoomey/vim-tmux-navigator",
    init = function()
      vim.g.tmux_navigator_no_mappings = 1
    end,
    cmd = { "TmuxNavigateLeft", "TmuxNavigateDown", "TmuxNavigateUp", "TmuxNavigateRight" },
    keys = {
      { "<M-Left>", "<cmd>TmuxNavigateLeft<cr>", desc = "Window/pane left" },
      { "<M-Down>", "<cmd>TmuxNavigateDown<cr>", desc = "Window/pane down" },
      { "<M-Up>", "<cmd>TmuxNavigateUp<cr>", desc = "Window/pane up" },
      { "<M-Right>", "<cmd>TmuxNavigateRight<cr>", desc = "Window/pane right" },
    },
  },
}
