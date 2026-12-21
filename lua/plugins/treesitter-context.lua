return {
    "nvim-treesitter/nvim-treesitter-context",
    opts = {
        -- Pinned headings force full-window redraws while scrolling Markdown tables.
        on_attach = function(buf)
            return vim.bo[buf].filetype ~= "markdown"
        end,
    },
}
