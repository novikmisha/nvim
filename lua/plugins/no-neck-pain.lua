return {
    "shortcuts/no-neck-pain.nvim",
    config = function()
        require("no-neck-pain").setup({
            width = 125,
            minSideBufferWidth = 4,
            autocmds = {
                enableOnVimEnter = true,
                skipEnteringNoNeckPainBuffer = false,
            },
            buffers = {
                right = {
                    enabled = false,
                },
            },
            integrations = { dashboard = { enabled = true } },
        })
    end,
}
