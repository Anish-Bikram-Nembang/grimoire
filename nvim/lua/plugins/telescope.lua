return {
	{
		"nvim-telescope/telescope.nvim",
		dependencies = {
			"nvim-lua/plenary.nvim",
			{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
		},
		keys = {
			{ "<leader>ff", function() require("telescope.builtin").find_files() end,           desc = "Find files" },
			{ "<leader>fg", function() require("telescope.builtin").live_grep() end,            desc = "Live grep" },
			{ "<leader>fb", function() require("telescope.builtin").buffers() end,              desc = "Find buffers" },
			{ "<leader>fh", function() require("telescope.builtin").help_tags() end,            desc = "Help tags" },
			{ "<leader>fd", function() require("telescope.builtin").diagnostics() end,          desc = "Diagnostics" },
			{ "<leader>fs", function() require("telescope.builtin").lsp_document_symbols() end, desc = "Document symbols" },
			{ "<leader>fr", function() require("telescope.builtin").lsp_references() end,       desc = "LSP references" },
			{ "<leader>fo", function() require("telescope.builtin").oldfiles() end,             desc = "Recent files" },
		},
		config = function()
			local telescope = require("telescope")

			telescope.setup({
				defaults = {
					file_ignore_patterns = { "node_modules", ".git/", "dist/", "build/" },
					layout_strategy = "horizontal",
					sorting_strategy = "ascending",
					layout_config = { prompt_position = "top" },
				},
				pickers = {
					find_files = { hidden = true },
					-- Search dotfiles too, but not git internals
					live_grep = { additional_args = { "--hidden", "--glob", "!**/.git/*" } },
				},
			})

			telescope.load_extension("fzf")
		end,
	},
}
