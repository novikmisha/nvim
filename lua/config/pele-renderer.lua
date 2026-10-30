local M = { id = "mermaid" }
local root = debug.getinfo(1, "S").source:sub(2):match("^(.*)/lua/config/[^/]+$")

function M.render(source)
    local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
    local dark = vim.o.background == "dark"
    local function hex(value, fallback)
        return value and string.format("#%06x", value) or fallback
    end
    local theme = {
        ["--pele-bg"] = hex(normal.bg, dark and "#282828" or "#fbf1c7"),
        ["--pele-fg"] = hex(normal.fg, dark and "#ebdbb2" or "#3c3836"),
        ["--pele-line"] = hex(normal.fg, dark and "#ebdbb2" or "#3c3836"),
        ["--pele-surface"] = dark and "#3c3836" or "#ebdbb2",
        ["--pele-surface-alt"] = dark and "#504945" or "#d5c4a1",
        ["--pele-border"] = "#928374",
        ["--pele-muted"] = "#928374",
        ["--pele-accent"] = "#83a598",
    }
    local encoded = vim.json.encode(theme)
    local terminal = require("image.utils.term").get_size()
    local width = terminal and math.floor(vim.api.nvim_win_get_width(0) * terminal.cell_width) or 1600
    local helper = root .. "/tools/pele/render.mjs"
    local cache = vim.fn.stdpath("cache") .. "/diagram-cache/pele"
    vim.fn.mkdir(cache, "p")
    local hash = vim.fn.sha256(source .. encoded .. width .. table.concat(vim.fn.readfile(helper), "\n"))
    local path = cache .. "/" .. hash .. ".png"
    if vim.fn.filereadable(path) == 1 then
        return { file_path = path }
    end
    local result = vim.system({ "node", helper, path, encoded, tostring(width) }, { stdin = source, text = true }):wait(10000)
    if result.code ~= 0 then
        vim.notify("Pele: " .. (result.stderr or "render failed") .. "\nInstall dependencies: npm ci --prefix " .. root .. "/tools/pele", vim.log.levels.ERROR)
        return nil
    end
    return { file_path = path }
end

function M.open()
    local buf = vim.api.nvim_get_current_buf()
    local cursor = vim.api.nvim_win_get_cursor(0)
    local tree = vim.treesitter.get_parser(buf, "markdown"):parse()[1]
    local node = tree:root():named_descendant_for_range(cursor[1] - 1, cursor[2], cursor[1] - 1, cursor[2])
    while node and node:type() ~= "fenced_code_block" do
        node = node:parent()
    end
    local language, source
    if node then
        for child in node:iter_children() do
            if child:type() == "info_string" then
                language = vim.treesitter.get_node_text(child, buf):match("^%s*(%S+)")
            elseif child:type() == "code_fence_content" then
                source = vim.treesitter.get_node_text(child, buf)
            end
        end
    end
    if language ~= "mermaid" or not source then
        vim.notify("Place the cursor inside a Mermaid code block.", vim.log.levels.INFO)
        return
    end
    local result = M.render(source)
    if result then
        local _, err = vim.ui.open(result.file_path)
        if err then
            vim.notify(tostring(err), vim.log.levels.ERROR)
        end
    end
end

return M
