return {
	{ 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
	{
		"nvim-telescope/telescope.nvim",
		branch = "0.1.x",

		dependencies = {
			"nvim-lua/plenary.nvim",
			{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
		},
		keys = {
			{ "<leader>ff", "<cmd>Telescope find_files<cr>",           desc = "Find files" },
			{ "<leader>fg", "<cmd>Telescope live_grep<cr>",            desc = "Live grep" },
			{ "<leader>fb", "<cmd>Telescope buffers<cr>",              desc = "Find buffers" },
			{ "<leader>fh", "<cmd>Telescope help_tags<cr>",            desc = "Help tags" },
			{ "<leader>fd", "<cmd>Telescope diagnostics<cr>",          desc = "Diagnostics" },
			{ "<leader>fs", "<cmd>Telescope lsp_document_symbols<cr>", desc = "Document symbols" },
			{ "<leader>fr", "<cmd>Telescope lsp_references<cr>",       desc = "LSP references" },
			{ "<leader>fo", "<cmd>Telescope oldfiles<cr>",             desc = "Recent files" },
		},
		config = function()
			local telescope = require("telescope")

			telescope.setup({
				defaults = {
					file_ignore_patterns = { "node_modules", ".git/", "dist/", "build/" },
					layout_strategy = "horizontal",
					sorting_strategy = "ascending",
					layout_config = { prompt_position = "top" },
					preview = {
						treesitter = false,
					},
				},
				pickers = {
					find_files = { hidden = true },
				},
			})

			telescope.load_extension("fzf")
		end,
	},
}
