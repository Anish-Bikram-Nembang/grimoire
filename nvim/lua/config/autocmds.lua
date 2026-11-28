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
