local api = vim.api
local default = "%!v:lua.LazyVim.statuscolumn()"
-- Neovim draws signs, folds and relative numbers without a Lua call per row.
local native = "%8(%C%s%=%l %)"

-- Keep the window full-width so the terminal can scroll whole rows.
local function center()
    for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
        local opts = vim.wo[win][0]
        if opts.statuscolumn == default or vim.trim(opts.statuscolumn) == native then
            local width = api.nvim_win_get_width(win)
            local margin = math.floor((width - 125) / 2)
            local regular = vim.bo[api.nvim_win_get_buf(win)].buftype == ""
                and api.nvim_win_get_config(win).relative == ""
            local column = regular and native or default
            if regular and not vim.t.center_disabled and margin >= 4 then
                -- Count the old separator and stay below Neovim's statuscolumn width limit.
                column = string.rep(" ", math.min(margin + 1, 35)) .. native
            end
            if opts.statuscolumn ~= column then
                opts.statuscolumn = column
            end
        end
    end
end

api.nvim_create_autocmd({ "VimEnter", "BufWinEnter", "TabEnter", "WinResized", "VimResized" }, {
    group = api.nvim_create_augroup("CenterText", { clear = true }),
    callback = center,
})

api.nvim_create_user_command("CenterText", function()
    vim.t.center_disabled = not vim.t.center_disabled
    center()
end, { desc = "Toggle left padding in this tab" })
