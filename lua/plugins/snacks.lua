local cursor_layout = {
    preset = "select",
    layout = {
        relative = "cursor",
        row = 1,
        width = 60,
        height = 15,
        border = "rounded",
    },
}

return {
    "snacks.nvim",
    opts = {
        dashboard = {
            preset = {
                pick = function(cmd, opts)
                    return LazyVim.pick(cmd, opts)()
                end,
                header = "i use neovim (btw)",
                keys = {},
            },
            sections = {
                { section = "header" },
            },
        },
        image = {
            resolve = function(path, src)
                if require("obsidian.api").path_is_note(path) then
                    return require("obsidian.api").resolve_image_path(src)
                end
            end,
        },
        picker = {
            hidden = true,
            ignored = true,
            sources = {
                lsp_declarations = { layout = cursor_layout },
                lsp_definitions = { layout = cursor_layout },
                lsp_implementations = { layout = cursor_layout },
                lsp_incoming_calls = { layout = cursor_layout },
                lsp_outgoing_calls = { layout = cursor_layout },
                lsp_references = { layout = cursor_layout },
                lsp_symbols = { layout = cursor_layout },
                lsp_workspace_symbols = { layout = cursor_layout },
                lsp_type_definitions = { layout = cursor_layout },
            },
        },
    },
    keys = {
        {
            "<leader>e",
            function()
                local explorerWin = Snacks.picker.get({ source = "explorer" })[1]
                if explorerWin == nil then
                    Snacks.picker.explorer()
                elseif explorerWin:is_focused() then
                    Snacks.picker.explorer()
                else
                    Snacks.picker.explorer()
                    Snacks.picker.explorer()
                end
            end,
            desc = "Toggle explorer",
        },
    },
}
