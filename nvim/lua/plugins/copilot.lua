return {
	"github/copilot.vim",
	event = "InsertEnter",
	config = function()
		vim.g.copilot_enabled = true
		vim.g.copilot_no_tab_map = true

		-- Accept suggestion with Ctrl-y
		vim.keymap.set("i", "<C-y>", 'copilot#Accept("")', {
			expr = true,
			replace_keycodes = false,
			desc = "Copilot accept",
		})
		vim.keymap.set("i", "<M-l>", "<Plug>(copilot-accept-word)", { desc = "Copilot accept word" })
		vim.keymap.set("i", "<C-]>", "<Plug>(copilot-next)", { desc = "Copilot next" })
		vim.keymap.set("i", "<M-]>", "<Plug>(copilot-prev)", { desc = "Copilot prev" })
		vim.keymap.set("i", "<C-e>", "<Plug>(copilot-dismiss)", { desc = "Copilot dismiss" })

		-- Toggle keybindings
		vim.keymap.set("n", "<leader>ct", ":CopilotToggle<CR>", { desc = "Toggle Copilot" })
		vim.keymap.set("n", "<leader>cd", ":Copilot disable<CR>", { desc = "Disable Copilot" })
		vim.keymap.set("n", "<leader>ce", ":Copilot enable<CR>", { desc = "Enable Copilot" })

		-- Filetypes
		vim.g.copilot_filetypes = {
			["*"] = true,
			["TelescopePrompt"] = false,
			["oil"] = false,
		}
	end,
}
