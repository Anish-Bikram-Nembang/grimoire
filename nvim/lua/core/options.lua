local opt = vim.opt

-- Line numbers
opt.number = true
opt.relativenumber = true -- relative nums = faster vertical motion

-- Indentation (override per filetype via autocmds)
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true -- spaces, not tabs
opt.smartindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true -- case-sensitive if you use uppercase
opt.hlsearch = false -- don't keep matches highlighted after search
opt.incsearch = true -- live search as you type

-- UI
opt.termguicolors = true -- full 24-bit color (needed for catppuccin)
opt.signcolumn = "yes" -- always show gutter (stops layout shifting)
opt.cursorline = true -- highlight current line
opt.scrolloff = 8 -- keep 8 lines visible above/below cursor
opt.wrap = false -- no line wrapping
opt.splitbelow = true -- new horizontal splits go below
opt.splitright = true -- new vertical splits go right

-- Clipboard
opt.clipboard = "unnamedplus" -- use system clipboard by default

-- Files
opt.swapfile = false
opt.backup = false
opt.undofile = true -- persistent undo across sessions!

-- Performance
opt.updatetime = 250 -- faster CursorHold (used by LSP hover)
opt.timeoutlen = 300 -- faster which-key popup
