return {
	{
		"nvim-treesitter/nvim-treesitter",
		build = ":TSUpdate",
		lazy = false,
		priority = 100,
		dependencies = {
			"nvim-treesitter/nvim-treesitter-textobjects",
		},
		config = function()
			require("nvim-treesitter").setup({
				ensure_installed = {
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
					"bash",
					"dockerfile",
				},
				auto_install = true,
				highlight = { enable = true },
				indent = { enable = true },
			})
		end,
	},
}
