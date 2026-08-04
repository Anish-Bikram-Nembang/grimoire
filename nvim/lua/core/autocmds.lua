local autocmd = vim.api.nvim_create_autocmd

-- Highlight yanked text briefly (visual feedback)
autocmd("TextYankPost", {
	callback = function()
		vim.highlight.on_yank()
	end,
})

-- JS/TS/Lua/HTML use 2-space indent
autocmd("FileType", {
	pattern = { "javascript", "typescript", "lua", "html", "css", "json", "yaml" },
	callback = function()
		vim.opt_local.tabstop = 2
		vim.opt_local.shiftwidth = 2
	end,
})

-- Remove trailing whitespace on save
autocmd("BufWritePre", {
	callback = function()
		vim.cmd([[%s/\s\+$//e]])
	end,
})

-- Auto-resize splits when terminal is resized
autocmd("VimResized", {
	callback = function()
		vim.cmd("tabdo wincmd =")
	end,
})
-- Save chosen theme to a file on change
autocmd("ColorScheme", {
	callback = function()
		local theme = vim.g.colors_name
		if theme then
			local f = io.open(vim.fn.stdpath("data") .. "/last_theme.txt", "w")
			if f then
				f:write(theme)
				f:close()
			end
		end
	end,
})
