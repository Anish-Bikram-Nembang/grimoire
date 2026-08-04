return {
	-- Auto close brackets and quotes
	{
		"windwp/nvim-autopairs",
		event = "InsertEnter",
		opts = { check_ts = true }, -- use treesitter to be smarter about context
	},

	-- Surround text objects: cs"' changes "hello" to 'hello', ysiw) wraps word in ()
	{
		"echasnovski/mini.surround",
		version = "*",
		opts = {
			mappings = {
				add = "gsa", -- add surrounding
				delete = "gsd", -- delete surrounding
				replace = "gsr", -- replace surrounding
				find = "gsf",
				find_prev = "gsF",
				highlight = "gsh",
			},
		},
	},

	-- File explorer (edits like a buffer — mv, rm, cp with vim motions)
	{
		"stevearc/oil.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		opts = {
			default_file_explorer = true,
			view_options = { show_hidden = true },
		},
		keys = {
			{ "-", "<cmd>Oil<cr>", desc = "Open Oil (file explorer)" },
		},
	},

	-- Better formatting
	{
		"stevearc/conform.nvim",
		event = "BufWritePre",
		opts = {
			format_on_save = {
				timeout_ms = 500,
				lsp_fallback = true, -- fall back to LSP formatter if no conform formatter
			},
			formatters_by_ft = {
				javascript = { "prettier" },
				typescript = { "prettier" },
				html = { "prettier" },
				css = { "prettier" },
				json = { "prettier" },
				python = { "black" },
				c = { "clang_format" },
				cpp = { "clang_format" },
				go = { "gofmt" },
				rust = { "rustfmt" },
				lua = { "stylua" },
			},
		},
	},
}
