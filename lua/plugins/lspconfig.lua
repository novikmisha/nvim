return {
    "neovim/nvim-lspconfig",
    dependencies = {
        "KostkaBrukowa/definition-or-references.nvim",
    },
    opts = {
        servers = {
            tsc = { mason = false },
            vtsls = { enabled = false },
            ["*"] = {
                keys = {
                    { "gd", false },
                    {
                        "gd",
                        function()
                            require("definition-or-references").definition_or_references()
                        end,
                        has = "definition",
                        desc = "Go to Definition or References",
                    },
                },
            },
        },
    },
}
