return {
    "OXY2DEV/markview.nvim",
    keys = {
        { "<leader>me", "<cmd>Markview toggle<cr>", desc = "Toggle Markview" },
        { "<leader>mh", "<cmd>Markview hybridToggle<cr>", desc = "Toggle Markview hybrid mode" },
    },
    --lazy = false, -- Not recommended
    -- ft = "markdown" -- If you decide to lazy-load anyway
    dependencies = {
        "3rd/diagram.nvim",
        "nvim-tree/nvim-web-devicons",
        "saghen/blink.cmp",
        {
            "gunasekar/markview-smart-tables.nvim",
            -- PR #2: keep fitted table rows individually navigable.
            commit = "b9af20a172aaf35fee90ac1e60182519f3b91ede",
            opts = {
                wrap_width = 0.9,
                wrap_minwidth = 5,
                per_line = true,
            },
        },
    },
    --event = "VeryLazy",
    config = function()
        local presets = require("markview.presets")
        local horizontal_rules_presets = presets.horizontal_rules
        require("markview").setup({

            preview = {
                enable = false,
                hybrid_modes = { "v", "V", "i" },
            },

            renderers = {
                markdown_table = function(buffer, item)
                    require("markview-smart-tables").render(buffer, item)
                end,
            },

            markdown = {
                headings = {
                    enable = true,

                    heading_1 = {
                        style = "icon",
                        sign = "󰌕 ",
                        sign_hl = "MarkviewHeading1Sign",

                        icon = "#  ",
                        hl = "MarkviewHeading1",
                    },
                    heading_2 = {
                        style = "icon",
                        sign = "󰌖 ",
                        sign_hl = "MarkviewHeading2Sign",

                        icon = "##  ",
                        hl = "MarkviewHeading2",
                    },
                    heading_3 = {
                        style = "icon",

                        icon = "###  ",
                        hl = "MarkviewHeading3",
                    },
                    heading_4 = {
                        style = "icon",

                        icon = "####  ",
                        hl = "MarkviewHeading4",
                    },
                    heading_5 = {
                        style = "icon",

                        icon = "#####  ",
                        hl = "MarkviewHeading5",
                    },
                    heading_6 = {
                        style = "icon",

                        icon = "######  ",
                        hl = "MarkviewHeading6",
                    },

                    shift_width = 2,
                },
                horizontal_rules = horizontal_rules_presets.thin,

                code_blocks = {
                    style = "block",

                    pad_amount = 4,
                    pad_char = " ",

                    border_hl = "CursorLine",
                },
            },
            latex = {
                enable = true,
                inline = { enable = true },
                block = { enable = true },
            },
        })
    end,
}
