local map = vim.keymap.set

-- Leader key (set before any plugin loads)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Basic QOL
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Save" })
map("n", "<leader>q", "<cmd>q<cr>", { desc = "Quit" })
map("n", "<leader>x", "<cmd>x<cr>", { desc = "Save and quit" })

-- Clear search highlight
map("n", "<Esc>", "<cmd>nohlsearch<cr>")

-- Better window navigation (no need for Ctrl-w prefix)
map("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
map("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })
map("n", "<C-j>", "<C-w>j", { desc = "Move to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Move to upper window" })

-- Resize windows with arrow keys
map("n", "<C-Up>", "<cmd>resize +2<cr>")
map("n", "<C-Down>", "<cmd>resize -2<cr>")
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>")
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>")

-- Move lines up/down in visual mode
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- Keep cursor centered when jumping
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")

-- Don't overwrite clipboard when pasting over selection
map("x", "<leader>p", '"_dP', { desc = "Paste without overwriting clipboard" })

-- Delete without yanking
map({ "n", "v" }, "<leader>d", '"_d', { desc = "Delete without clipboard" })

-- Quick split
map("n", "<leader>sv", "<cmd>vsplit<cr>", { desc = "Vertical split" })
map("n", "<leader>sh", "<cmd>split<cr>", { desc = "Horizontal split" })

-- ── Theme switching ─────────────────────────────────────────────────
local themes = {
	{ name = "Catppuccin Mocha", cmd = "catppuccin-mocha" },
	{ name = "Catppuccin Latte", cmd = "catppuccin-latte" },
	{ name = "Tokyo Night", cmd = "tokyonight-night" },
	{ name = "Tokyo Night Storm", cmd = "tokyonight-storm" },
	{ name = "Kanagawa Wave", cmd = "kanagawa-wave" },
	{ name = "Kanagawa Dragon", cmd = "kanagawa-dragon" },
	{ name = "Rose Pine", cmd = "rose-pine" },
	{ name = "Rose Pine Moon", cmd = "rose-pine-moon" },
	{ name = "Gruvbox Dark", cmd = "gruvbox" },
}

-- Cycle to next theme
local theme_index = 1
map("n", "<leader>tn", function()
	theme_index = (theme_index % #themes) + 1
	vim.cmd.colorscheme(themes[theme_index].cmd)
	vim.notify("Theme: " .. themes[theme_index].name, vim.log.levels.INFO)
end, { desc = "Next theme" })

-- Cycle to previous theme
map("n", "<leader>tp", function()
	theme_index = ((theme_index - 2) % #themes) + 1
	vim.cmd.colorscheme(themes[theme_index].cmd)
	vim.notify("Theme: " .. themes[theme_index].name, vim.log.levels.INFO)
end, { desc = "Prev theme" })

-- Pick theme with Telescope
map("n", "<leader>tt", function()
	local pickers = require("telescope.pickers")
	local finders = require("telescope.finders")
	local conf = require("telescope.config").values
	local actions = require("telescope.actions")
	local astate = require("telescope.actions.state")

	pickers
		.new({}, {
			prompt_title = "Themes",
			finder = finders.new_table({
				results = themes,
				entry_maker = function(t)
					return { value = t, display = t.name, ordinal = t.name }
				end,
			}),
			sorter = conf.generic_sorter({}),
			-- Live preview as you scroll through
			attach_mappings = function(prompt_bufnr)
				-- Preview on cursor move
				vim.api.nvim_create_autocmd("CursorMoved", {
					buffer = prompt_bufnr,
					callback = function()
						local sel = astate.get_selected_entry()
						if sel then
							pcall(vim.cmd.colorscheme, sel.value.cmd)
						end
					end,
				})
				actions.select_default:replace(function()
					local sel = astate.get_selected_entry()
					actions.close(prompt_bufnr)
					if sel then
						vim.cmd.colorscheme(sel.value.cmd)
						vim.notify("Theme: " .. sel.value.name, vim.log.levels.INFO)
						-- Find and update index so cycle keybinds stay in sync
						for i, t in ipairs(themes) do
							if t.cmd == sel.value.cmd then
								theme_index = i
							end
						end
					end
				end)
				return true
			end,
		})
		:find()
end, { desc = "Pick theme" })

-- Toggle transparent background
-- Toggle transparent background
map("n", "<leader>bt", function()
	vim.g.transparent_enabled = not vim.g.transparent_enabled
	vim.cmd.colorscheme(vim.g.colors_name) -- reload current theme; autocmd checks the flag
	vim.notify("Transparent background " .. (vim.g.transparent_enabled and "on" or "off"), vim.log.levels.INFO)
end, { desc = "Toggle transparent background" })
