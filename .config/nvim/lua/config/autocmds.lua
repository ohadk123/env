-- ================================================================================================
-- TITLE : auto-commands
-- ABOUT : automatically run code on defined events (e.g. save, yank)
-- ================================================================================================

-- Restore last cursor position when reopening a file
local last_cursor_group = vim.api.nvim_create_augroup("LastCursorGroup", {})
vim.api.nvim_create_autocmd("BufReadPost", {
    group = last_cursor_group,
    callback = function()
        local mark = vim.api.nvim_buf_get_mark(0, '"')
        local lcount = vim.api.nvim_buf_line_count(0)
        if mark[1] > 0 and mark[1] <= lcount then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})

-- Highlight the yanked text for 200ms
local highlight_yank_group = vim.api.nvim_create_augroup("HighlightYank", {})
vim.api.nvim_create_autocmd("TextYankPost", {
    group = highlight_yank_group,
    pattern = "*",
    callback = function()
        vim.hl.on_yank({
            higroup = "IncSearch",
            timeout = 200,
        })
    end,
})

-- format on save using efm langserver and configured formatters
local lsp_fmt_group = vim.api.nvim_create_augroup("FormatOnSaveGroup", {})
vim.api.nvim_create_autocmd("BufWritePre", {
    group = lsp_fmt_group,
    callback = function()
        local efm = vim.lsp.get_clients({ name = "efm" })
        if vim.tbl_isempty(efm) then
            return
        end
        vim.lsp.buf.format({ name = "efm", async = true })
    end,
})

-- Show spaces as · only within the visual selection using extmarks
local visual_ws_ns = vim.api.nvim_create_namespace("visual_whitespace")

local function update_visual_ws()
    local buf = vim.api.nvim_get_current_buf()
    vim.api.nvim_buf_clear_namespace(buf, visual_ws_ns, 0, -1)
    local mode = vim.fn.mode()
    if not mode:match("^[vV\22]") then return end

    local s = vim.fn.getpos("v")
    local e = vim.fn.getpos(".")
    local sl, sc = s[2] - 1, s[3] - 1
    local el, ec = e[2] - 1, e[3] - 1
    if sl > el or (sl == el and sc > ec) then
        sl, sc, el, ec = el, ec, sl, sc
    end

    for lnum = sl, el do
        local line = vim.api.nvim_buf_get_lines(buf, lnum, lnum + 1, false)[1] or ""
        local col_start, col_end
        if mode:find("\22") then
            col_start, col_end = math.min(sc, ec), math.max(sc, ec)
        elseif mode == "v" then
            col_start = (lnum == sl) and sc or 0
            col_end   = (lnum == el) and ec or (#line - 1)
        else
            col_start, col_end = 0, #line - 1
        end
        for col = col_start, math.min(col_end, #line - 1) do
            local byte = line:sub(col + 1, col + 1)
            local char
            if byte == " " then
                char = "·"
            elseif byte == "\t" then
                char = "»"
            elseif byte == "\xc2" and line:sub(col + 2, col + 2) == "\xa0" then
                char = "␣"
            end
            if char then
                vim.api.nvim_buf_set_extmark(buf, visual_ws_ns, lnum, col, {
                    virt_text = { { char, "NonText" } },
                    virt_text_pos = "overlay",
                    hl_mode = "combine",
                })
            end
        end
    end
end

local visual_ws_group = vim.api.nvim_create_augroup("VisualWhitespace", {})
vim.api.nvim_create_autocmd({ "ModeChanged", "CursorMoved" }, {
    group = visual_ws_group,
    callback = function()
        local buf = vim.api.nvim_get_current_buf()
        if vim.fn.mode():match("^[vV\22]") then
            update_visual_ws()
        else
            vim.api.nvim_buf_clear_namespace(buf, visual_ws_ns, 0, -1)
        end
    end,
})

-- Colorscheme from ~/env/themes/current; apply-color.sh sends SIGUSR1 to switch running instances
local function apply_theme()
    vim.o.background = "dark"
    local ok, err = pcall(dofile, vim.fn.expand("~/env/themes/current/nvim.lua"))
    if not ok then
        vim.notify("theme: " .. err, vim.log.levels.WARN)
    end
end
apply_theme()
vim.api.nvim_create_autocmd("Signal", { pattern = "SIGUSR1", callback = apply_theme })
