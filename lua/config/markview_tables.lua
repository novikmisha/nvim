local api = vim.api
local autocmds = require("markview.autocmds")
local markdown = require("markview.renderers.markdown")

local function can_reuse(buf)
    local saved = vim.b[buf].markview_table
    if not saved or saved.tick ~= api.nvim_buf_get_changedtick(buf) or saved.win ~= api.nvim_get_current_win() then
        return false
    end
    if require("markview.state").get_splitview_source() == buf or #vim.fn.win_findbuf(buf) ~= 1 then
        return false
    end

    local view = vim.fn.getwininfo(saved.win)[1]
    if view.width - view.textoff ~= saved.width or view.height ~= saved.height or vim.wo.wrap ~= saved.wrap then
        return false
    end
    if view.topline <= saved.first or view.botline >= saved.last then
        return false
    end

    -- Markview may have cleared the table without changing the buffer.
    local row = view.topline - 1
    return #api.nvim_buf_get_extmarks(buf, markdown.ns, { row, 0 }, { row, -1 }, { limit = 1 }) > 0
end

-- Skip only cursor-driven refreshes. Markview still handles edits, mode changes and explicit redraws.
local use_delay = autocmds.use_delay
autocmds.use_delay = function(buf, event, args)
    local delay, ignore = use_delay(buf, event, args)
    if not ignore and event == "CursorMoved" and vim.fn.mode() == "n" and can_reuse(buf) then
        return delay, true
    end
    return delay, ignore
end

return function(buf, item)
    markdown.table(buf, item)
    if #item.rows <= 500 or buf ~= api.nvim_get_current_buf() or vim.bo[buf].filetype ~= "markdown" then
        return
    end
    local win = api.nvim_get_current_win()
    local view = vim.fn.getwininfo(win)[1]
    vim.b[buf].markview_table = {
        tick = api.nvim_buf_get_changedtick(buf),
        win = win,
        width = view.width - view.textoff,
        height = view.height,
        wrap = vim.wo.wrap,
        first = item.range.row_start + 1,
        last = item.range.row_end,
    }
end
