-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
-- vim.keymap.set("x", "<leader>p", [["_dP]])

--vim.keymap.set({ "i", "s" }, "<C-p>", "<Nop>")
--vim.keymap.set({ "i", "s" }, "<C-n>", "<Nop>")

vim.keymap.set("n", "<F2>", function()
  vim.diagnostic.goto_next({ severity = vim.diagnostic.severity.ERROR })
end, { desc = "Jump to next error" })
