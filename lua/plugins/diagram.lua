return {
    "3rd/diagram.nvim",
    keys = {
        {
            "<leader>mo",
            function()
                require("config.pele-renderer").open()
            end,
            ft = "markdown",
            desc = "Open Mermaid diagram in default viewer",
        },
    },
    build = function()
        local output = vim.fn.system({ "npm", "ci", "--prefix", vim.fn.stdpath("config") .. "/tools/pele" })
        if vim.v.shell_error ~= 0 then
            error(output)
        end
    end,
    dependencies = {
        {
            "3rd/image.nvim",
            build = false,
            opts = {
                backend = "kitty",
                processor = "magick_cli",
                integrations = { markdown = { enabled = false } },
                max_width_window_percentage = 100,
                max_height_window_percentage = 50,
            },
        },
    },
    config = function()
        local diagram = require("diagram")
        local markdown = vim.deepcopy(require("diagram.integrations.markdown"))
        local function active(buf)
            return vim.b[buf].pele_enabled and vim.fn.mode():sub(1, 1) ~= "i"
        end
        markdown.renderers = { require("config.pele-renderer") }
        local query = markdown.query_buffer_diagrams
        markdown.query_buffer_diagrams = function(buf)
            if not active(buf) then
                return {}
            end
            return vim.tbl_filter(function(item)
                return item.renderer_id == "mermaid"
            end, query(buf))
        end
        diagram.setup({
            integrations = { markdown },
            events = { render_buffer = {}, clear_buffer = {} },
        })
        local group = vim.api.nvim_create_augroup("MarkviewPele", { clear = true })
        local function render(buf)
            if active(buf) and vim.api.nvim_get_current_buf() == buf then
                diagram.render()
            end
        end
        vim.api.nvim_create_autocmd("User", {
            group = group,
            pattern = { "MarkviewEnable", "MarkviewDisable", "MarkviewDetach" },
            callback = function(event)
                local buf = event.data.buffer
                vim.b[buf].pele_enabled = event.match == "MarkviewEnable" or nil
                if vim.b[buf].pele_enabled then
                    vim.schedule(function()
                        render(buf)
                    end)
                elseif vim.api.nvim_buf_is_valid(buf) then
                    vim.api.nvim_buf_call(buf, diagram.clear)
                end
            end,
        })
        vim.api.nvim_create_autocmd("InsertEnter", {
            group = group,
            callback = diagram.clear,
        })
        vim.api.nvim_create_autocmd({ "InsertLeave", "TextChanged", "BufWinEnter" }, {
            group = group,
            callback = function(event)
                vim.schedule(function()
                    render(event.buf)
                end)
            end,
        })
    end,
}
