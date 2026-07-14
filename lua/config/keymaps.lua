-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
-- vim.keymap.set("x", "<leader>p", [["_dP]])

--vim.keymap.set({ "i", "s" }, "<C-p>", "<Nop>")
--vim.keymap.set({ "i", "s" }, "<C-n>", "<Nop>")

--[[
vim.keymap.set(
  "n",
  "<F2>",
  require("custom.goto_error_then_hint").goto_error_then_hint,
  { desc = "Go to next [D]iagnostic message" }
)
--]]
