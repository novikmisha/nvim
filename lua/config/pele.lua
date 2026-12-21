local api = vim.api
local terminal = require("snacks.image.terminal")
local group = api.nvim_create_augroup("MarkviewPele", { clear = true })
local root = vim.fn.stdpath("config") .. "/pele"
local previews, ids = {}, {}
local worker
local cache, bytes = {}, 0
local cache_limit = 16 * 1024 * 1024

-- Rex supports the same inline graphics as Kitty.
if vim.env.TERM_PROGRAM == "rex" then
    table.insert(terminal.envs(), 1, { name = "rex", detected = true, supported = true, placeholders = true })
end

-- One Node process serves all buffers. Stop after two idle minutes or a stalled request.
local function reset_timeout(job)
    if job.timer then
        vim.fn.timer_stop(job.timer)
    end
    job.timer = vim.fn.timer_start(next(job.pending) and 15000 or 120000, function()
        vim.fn.jobstop(job.id)
    end)
end

local function deliver(job, result)
    if result.data and #result.data <= cache_limit then
        if bytes + #result.data > cache_limit then
            cache, bytes = {}, 0
        end
        cache[result.key] = result
        bytes = bytes + #result.data
    end
    local callbacks = job.pending[result.key]
    job.pending[result.key] = nil
    reset_timeout(job)
    for _, callback in ipairs(callbacks) do
        callback(result)
    end
end

local function start(warm)
    if worker then
        return worker
    end
    if vim.fn.executable("node") == 0 or vim.fn.isdirectory(root .. "/node_modules/pele") == 0 then
        return
    end
    local job = { parts = {}, pending = {} }
    job.id = vim.fn.jobstart({ "node", root .. "/render.mjs", warm and "--warm" or nil }, {
        env = { NODE_DISABLE_COMPILE_CACHE = "1" },
        on_stdout = function(_, lines)
            -- A PNG can span multiple reads. Each complete line is one JSON reply.
            for i, text in ipairs(lines) do
                if i > 1 then
                    deliver(job, vim.json.decode(table.concat(job.parts)))
                    job.parts = {}
                end
                table.insert(job.parts, text)
            end
        end,
        on_exit = function()
            vim.fn.timer_stop(job.timer)
            worker = nil
            if next(job.pending) then
                vim.notify("Pele renderer stopped or timed out", vim.log.levels.WARN)
            end
        end,
    })
    if job.id > 0 then
        worker = job
        reset_timeout(job)
    end
    return worker
end

local function request(item, target, done)
    local source = table.concat(item.text, "\n", 2, #item.text - 1)
    local color = Snacks.util.color
    local dark = vim.o.background == "dark"
    local fg = color("Normal") or (dark and "#ebdbb2" or "#3c3836")
    local theme = {
        ["--pele-bg"] = color("Normal", "bg") or (dark and "#282828" or "#fbf1c7"),
        ["--pele-fg"] = fg,
        ["--pele-line"] = fg,
        ["--pele-surface"] = color("CursorLine", "bg"),
        ["--pele-surface-alt"] = color("Visual", "bg"),
        ["--pele-border"] = color("Comment"),
        ["--pele-muted"] = color("Comment"),
        ["--pele-accent"] = color("Function"),
    }
    -- Each browser tab needs its own single-use URL.
    local key = target == "browser" and tostring(vim.uv.hrtime()) or vim.fn.sha256(source .. vim.json.encode(theme))
    if cache[key] then
        return done(cache[key])
    end
    local job = start()
    if not job then
        return vim.notify_once("Pele needs Node 20.6+ and npm ci --prefix " .. root, vim.log.levels.WARN)
    end
    if job.pending[key] then
        return table.insert(job.pending[key], done)
    end
    job.pending[key] = { done }
    reset_timeout(job)
    local message = { key = key, source = source, theme = theme, target = target }
    vim.fn.chansend(job.id, vim.json.encode(message) .. "\n")
end

local function is_diagram(item)
    return item.language == "mermaid" and item.range.end_delim and #item.text >= 3
end

local function open_browser()
    local buf = api.nvim_get_current_buf()
    local row = api.nvim_win_get_cursor(0)[1] - 1
    local _, parsed = require("markview.parser").parse(buf, 0, -1, false)
    local diagrams = {}
    for _, item in ipairs(vim.tbl_get(parsed, "markdown", "markdown_code_block") or {}) do
        local range = item.range
        if is_diagram(item) then
            if row >= range.row_start and row <= range.end_delim[1] then
                diagrams = { item }
                break
            end
            table.insert(diagrams, item)
        end
    end
    if #diagrams ~= 1 then
        return vim.notify(#diagrams == 0 and "No Mermaid diagram found" or "Place the cursor inside a Mermaid diagram")
    end
    request(diagrams[1], "browser", function(result)
        if result.error then
            return vim.notify(result.error, vim.log.levels.WARN)
        end
        local _, err = vim.ui.open(result.url)
        if err then
            vim.notify(err, vim.log.levels.WARN)
        end
    end)
end

-- Use Snacks for layout, bypassing its file-based converter.
local function draw(image)
    local state = image:state()
    local loc = state.loc
    if #state.wins > 0 and not vim.deep_equal(image.loc, loc) then
        image.loc = loc
        terminal.request({ a = "p", U = 1, C = 1, i = image.id, p = image.id, c = loc.width, r = loc.height })
        image:render_grid(loc)
    end
end

local function show(buf, range, png)
    local id = 0xfffffe -- Allocate from the opposite end of Snacks' 24-bit ID space.
    while ids[id] do
        id = id - 1
    end
    local info = { size = { width = png.width, height = png.height }, dpi = { width = 72, height = 72 } }
    local opts = vim.tbl_extend("force", Snacks.image.config.doc, {
        range = range,
        pos = { range[1], range[2] },
        conceal = true,
        type = "chart",
    })
    local image = { id = id, buf = buf, eids = {}, img = { id = id, info = info }, opts = opts }
    ids[id] = setmetatable(image, Snacks.image.placement)
    -- Kitty direct transmission uses 4096-character base64 chunks.
    for i = 1, #png.data, 4096 do
        local chunk = i == 1 and { t = "d", f = 100, i = id } or {}
        chunk.data = png.data:sub(i, i + 4095)
        chunk.m = i + 4095 < #png.data and 1 or 0
        terminal.request(chunk)
    end
    draw(image)
    return image
end

local function clear(buf)
    for _, image in pairs(previews[buf] or {}) do
        if image.id then
            ids[image.id] = nil
            terminal.request({ a = "d", d = "I", i = image.id })
            if api.nvim_buf_is_valid(buf) then
                image:_render({})
            end
        end
    end
    previews[buf] = nil
end

local function on(events, callback, pattern)
    api.nvim_create_autocmd(events, { group = group, callback = callback, pattern = pattern })
end

on("FileType", function(event)
    vim.keymap.set("n", "<leader>mo", open_browser, { buffer = event.buf, desc = "Open Mermaid in browser" })
    -- Let Markview own Mermaid fences. Keep Snacks' math and image handling.
    local query = vim.treesitter.query.get("markdown", "images")
    for id, pattern in pairs(query and query.info.patterns or {}) do
        for _, predicate in ipairs(pattern) do
            if predicate[3] == "chart.mmd" then
                query.query:disable_pattern(id)
            end
        end
    end
    if event.buf == api.nvim_get_current_buf() and vim.fn.search([[^\s*[`~]\{3,}\s*mermaid\>]], "cnw", 0, 10) > 0 then
        start(true)
    end
end, "markdown")

on("User", function(event)
    clear(event.data.buffer or event.data.preview_buffer)
end, { "MarkviewDisable", "MarkviewDetach", "MarkviewSplitviewClose" })

on({ "ModeChanged", "BufUnload", "FileChangedShellPost" }, function(event)
    if previews[event.buf] and (event.event ~= "ModeChanged" or not require("markview.actions").in_preview_mode()) then
        clear(event.buf)
    end
end)
on({ "BufWinEnter", "TabEnter", "WinResized", "VimResized" }, function()
    for _, image in pairs(ids) do
        draw(image)
    end
end)
on("VimLeavePre", function()
    for buf in pairs(previews) do
        clear(buf)
    end
end)

return function(buf, item)
    if not is_diagram(item) then
        return require("markview.renderers.markdown").code_block(buf, item)
    end
    local first, last = item.range.start_delim, item.range.end_delim
    -- Buffer changes include Markview rewriting its split preview.
    if not vim.b[buf].pele_watching then
        vim.b[buf].pele_watching = api.nvim_buf_attach(buf, false, {
            on_lines = function()
                clear(buf)
            end,
            on_detach = function()
                vim.b[buf].pele_watching = nil
            end,
        })
    end
    local row = first[1] + 1
    local blocks = previews[buf] or {}
    if blocks[row] then
        return
    end
    previews[buf] = blocks
    blocks[row] = {} -- Reserve this row while the renderer is busy.
    terminal.detect(function()
        if previews[buf] ~= blocks then
            return
        end
        if not terminal.env().placeholders then
            return vim.notify_once("Pele needs inline terminal graphics", vim.log.levels.WARN)
        end
        request(item, "inline", function(png)
            if previews[buf] ~= blocks then
                return
            end
            if png.error then
                return vim.notify_once(("Pele, line %d — %s"):format(row, png.error), vim.log.levels.WARN)
            end
            blocks[row] = show(buf, { row, first[2], last[3] + 1, last[4] }, png)
        end)
    end)
end
