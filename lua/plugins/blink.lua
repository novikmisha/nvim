return {
    "saghen/blink.cmp",
    opts = {
        sources = {
            default = function()
                return { "lsp", "snippets", "path" }
            end,
        },
        completion = {
            trigger = {
                show_in_snippet = false,
            },
        },
        keymap = {
            preset = "super-tab",
            ["Enter"] = {
                "snippet_forward",
                "fallback",
            },
        },
    },
}
