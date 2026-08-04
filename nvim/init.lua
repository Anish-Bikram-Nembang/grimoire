require("core.options")
require("core.keymaps")
require("core.autocmds")

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable",
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

-- Restore last theme on startup
local theme_file = vim.fn.stdpath("data") .. "/last_theme.txt"
local f = io.open(theme_file, "r")
if f then
	local saved = f:read("*l")
	f:close()
	-- defer so lazy has time to load the colorscheme plugin
	vim.defer_fn(function()
		pcall(vim.cmd.colorscheme, saved)
	end, 0)
end

require("lazy").setup("plugins", {
	change_detection = { notify = false },
	rocks = { enabled = false },
	performance = {
		rtp = {
			reset = false,
		},
	},
})
