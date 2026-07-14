return {
    "sotte/presenting.nvim",
    opts = {
        -- fill in your options here
        -- see :help Presenting.config
    },
    config = function()
        require("presenting").setup({
            options = {
                width = 125,
            },
        })

        vim.api.nvim_buf_create_user_command(0, "Presenting", function()
            vim.api.nvim_set_hl(0, "NormalFloat", { bg = "NONE" })
            Presenting.toggle()
        end, {})
    end,
}
