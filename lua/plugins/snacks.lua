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
