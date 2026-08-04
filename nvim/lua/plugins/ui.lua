return {
	-- Colorscheme
	{
		"catppuccin/nvim",
		name = "catppuccin",
		lazy = false,
		priority = 1000, -- load before everything else
		opts = {
			flavour = "mocha", -- latte | frappe | macchiato | mocha
			integrations = {
				telescope = true,
				treesitter = true,
				mason = true,
				harpoon = true,
				gitsigns = true,
				cmp = true,
				which_key = true,
			},
		},
		config = function(_, opts)
			require("catppuccin").setup(opts)
			vim.cmd.colorscheme("catppuccin")
		end,
	},

	-- Statusline
	{
		"nvim-lualine/lualine.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons", "catppuccin/nvim" },
		opts = {
			options = {
				theme = "auto",
				component_separators = "|",
				section_separators = "",
			},
			sections = {
				lualine_a = { "mode" },
				lualine_b = { "branch", "diff", "diagnostics" },
				lualine_c = { { "filename", path = 1 } }, -- show relative path
				lualine_x = { "filetype" },
				lualine_y = { "progress" },
				lualine_z = { "location" },
			},
		},
	},

	-- Shows available keybinds when you pause mid-chord
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = { delay = 300 },
	},

	-- Highlights TODO/FIXME/HACK/NOTE comments
	{
		"folke/todo-comments.nvim",
		event = "BufReadPost",
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = {},
	},

	-- Icons (required by telescope, lualine etc.)
	{ "nvim-tree/nvim-web-devicons", lazy = true },
}
