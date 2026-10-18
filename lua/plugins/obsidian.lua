return {
    "obsidian-nvim/obsidian.nvim",
    version = "*",
    lazy = true,
    ft = "markdown",
    event = "VeryLazy",
    keys = {
        { "<leader>on", "<cmd>Obsidian new<cr>" },
        { "<leader>ot", "<cmd>Obsidian new_from_template<cr>" },
    },
    dependencies = {
        "OXY2DEV/markview.nvim",
    },
    config = function()
        require("obsidian").setup({
            legacy_commands = false,
            workspaces = {
                {
                    name = "personal",
                    path = "~/vaults/personal",
                },
                {
                    name = "work",
                    path = "~/vaults/work",
                },
            },
            picker = {
                name = "snacks.picker",
            },
            -- completion = {
            --   nvim_cmp = false,
            --   blink = true,
            --    min_chars = 2,
            --},
            ui = {
                enable = false,
                enabled = false,
            },
            daily_notes = {
                folder = "notes/dailies",
            },
            templates = {
                enabled = true,
                folder = "templates",
            },
            note_id_func = function(title)
                return title:gsub(" ", "-"):gsub("\\[\\^A-Za-z0-9-\\]", ""):lower()
            end,
            note_path_func = function(spec)
                local path = spec.dir / tostring(spec.id)
                return path:with_suffix(".md")
            end,
        })
    end,
}
