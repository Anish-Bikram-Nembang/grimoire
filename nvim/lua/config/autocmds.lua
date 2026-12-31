local autocmd = vim.api.nvim_create_autocmd

-- Highlight yanked text briefly (visual feedback)
autocmd("TextYankPost", {
    callback = function()
        vim.hl.hl_op()
    end,
})

-- JS/TS/JSX/TSX/Lua/HTML use 2-space indent
autocmd("FileType", {
    pattern = {
        "javascript",
        "javascriptreact",
        "typescript",
        "typescriptreact",
        "lua",
        "html",
        "css",
        "json",
        "yaml",
    },
    callback = function()
        vim.opt_local.tabstop = 2
        vim.opt_local.shiftwidth = 2
    end,
})

-- Remove trailing whitespace on save, unless autoformat is off for this buffer.
-- Markdown is skipped because two trailing spaces are a line break there.
autocmd("BufWritePre", {
    callback = function()
        if vim.g.disable_autoformat or vim.b.disable_autoformat then
            return
        end
        if vim.bo.buftype ~= "" or not vim.bo.modifiable or vim.bo.filetype == "markdown" then
            return
        end
        -- Keep the cursor, scroll position and last search where they were
        local view = vim.fn.winsaveview()
        vim.cmd([[keepjumps keeppatterns %s/\s\+$//e]])
        vim.fn.winrestview(view)
    end,
})

-- Auto-resize splits when terminal is resized
autocmd("VimResized", {
    callback = function()
        vim.cmd("tabdo wincmd =")
    end,
})

-- Let Godot reuse this Neovim through ~/.local/bin/godot-nvim.
autocmd("VimEnter", {
    callback = function()
        local in_godot_project = vim.fn.filereadable("project.godot") == 1
            or vim.fs.root(0, { "project.godot" }) ~= nil
        if not in_godot_project then
            return
        end

        local sock = (vim.env.XDG_RUNTIME_DIR or "/tmp") .. "/godot-nvim.sock"
        if vim.v.servername == sock then
            return
        end

        pcall(vim.fn.serverstart, sock)
    end,
})
