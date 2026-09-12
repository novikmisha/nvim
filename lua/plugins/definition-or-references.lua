return {
    "KostkaBrukowa/definition-or-references.nvim",
    lazy = false,
    opts = {
        on_references_result = function()
            Snacks.picker.lsp_references()
        end,
        notify_options = {
            errors = true,
            on_definition_no_reference = true,
            no_definition_no_reference = true,
            on_definition_one_reference = false,
            no_definition_one_reference = false,
        },
    },
}
