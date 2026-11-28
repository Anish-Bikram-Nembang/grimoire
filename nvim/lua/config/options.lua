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
opt.smartcase = true
opt.hlsearch = false
opt.incsearch = true

-- UI
opt.signcolumn = "yes"
opt.cursorline = true
opt.scrolloff = 8
opt.wrap = false
opt.splitbelow = true
opt.splitright = true

-- Clipboard
opt.clipboard = "unnamedplus"

-- Files
opt.swapfile = false
opt.backup = false
opt.undofile = true
