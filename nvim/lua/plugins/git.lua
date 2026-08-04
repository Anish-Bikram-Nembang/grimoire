return {
	-- Inline git signs + hunk operations
	{
		"lewis6991/gitsigns.nvim",
		event = "BufReadPost",
		opts = {
			signs = {
				add = { text = "▎" },
				change = { text = "▎" },
				delete = { text = "" },
			},
			on_attach = function(bufnr)
				local gs = package.loaded.gitsigns
				local map = vim.keymap.set

				-- Navigate hunks
				map("n", "]h", gs.next_hunk, { buffer = bufnr, desc = "Next hunk" })
				map("n", "[h", gs.prev_hunk, { buffer = bufnr, desc = "Prev hunk" })
				-- Stage / reset individual hunks without leaving the file
				map("n", "<leader>hs", gs.stage_hunk, { buffer = bufnr, desc = "Stage hunk" })
				map("n", "<leader>hr", gs.reset_hunk, { buffer = bufnr, desc = "Reset hunk" })
				map("n", "<leader>hb", gs.blame_line, { buffer = bufnr, desc = "Blame line" })
				map("n", "<leader>hd", gs.diffthis, { buffer = bufnr, desc = "Diff this" })
			end,
		},
	},

	-- Full git porcelain inside nvim
	{
		"tpope/vim-fugitive",
		keys = {
			{ "<leader>gs", "<cmd>Git<cr>", desc = "Git status" },
			{ "<leader>gc", "<cmd>Git commit<cr>", desc = "Git commit" },
			{ "<leader>gp", "<cmd>Git push<cr>", desc = "Git push" },
			{ "<leader>gl", "<cmd>Git log<cr>", desc = "Git log" },
			{ "<leader>gb", "<cmd>Git blame<cr>", desc = "Git blame" },
		},
	},
}
