-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")
--
--
vim.api.nvim_create_autocmd("FileType", {
    pattern = { "markdown", "txt" },
    callback = function()
        vim.opt_local.spell = false
    end,
})

vim.api.nvim_create_user_command("LspInfo", "checkhealth vim.lsp", { desc = "Show LSP Info" })

vim.api.nvim_create_autocmd("VimEnter", {
    callback = function()
        local root = LazyVim.root.get()
        local dir = root ~= nil and root or vim.fn.getcwd()
        local shada_dir = vim.fn.stdpath("state") .. "/shada"
        local shada_file = shada_dir .. "/" .. vim.fn.sha256(dir) .. ".shada"
        vim.o.shadafile = shada_file
        if vim.fn.filereadable(shada_file) == 1 then
            vim.cmd("rshada")
        end
    end,
})
