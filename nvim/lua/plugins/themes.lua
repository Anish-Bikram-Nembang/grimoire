-- Transparent background state (default: on)
if vim.g.transparent_enabled == nil then
	vim.g.transparent_enabled = true
end

local transparent_groups = {
	"Normal",
	"NormalNC",
	"NormalFloat",
	"FloatBorder",
	"SignColumn",
	"StatusLine",
	"StatusLineNC",
	"TabLine",
	"TabLineFill",
	"TabLineSel",
	"EndOfBuffer",
	"LineNr",
	"CursorLineNr",
}

vim.api.nvim_create_autocmd("ColorScheme", {
	callback = function()
		if vim.g.transparent_enabled then
			for _, group in ipairs(transparent_groups) do
				vim.api.nvim_set_hl(0, group, { bg = "none" })
			end
		end
	end,
})

return {
	-- your theme collection
	{ "catppuccin/nvim", name = "catppuccin", lazy = true },
	{ "folke/tokyonight.nvim", lazy = true },
	{ "rebelot/kanagawa.nvim", lazy = true },
	{ "rose-pine/neovim", name = "rose-pine", lazy = true },
	{ "ellisonleao/gruvbox.nvim", lazy = true },

	-- theme switcher logic (no extra plugin needed, just config)
	{
		"nvim-telescope/telescope.nvim", -- already installed, just adding keymaps
		optional = true,
		config = function()
			-- noop here, keymaps defined below
		end,
	},
}
