-- Autocommands: code that runs on an event. See :help autocmd-events.
-- The group with clear = true avoids duplicates if this file is loaded again.
local group = vim.api.nvim_create_augroup("user_config", { clear = true })

-- Briefly highlight the text you just copied
vim.api.nvim_create_autocmd("TextYankPost", {
    group = group,
    desc = "Highlight yanked text",
    callback = function()
        vim.hl.on_yank()
    end,
})

-- Reopen a file at the line where you left it
vim.api.nvim_create_autocmd("BufReadPost", {
    group = group,
    desc = "Restore last cursor position",
    callback = function(args)
        local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
        local lines = vim.api.nvim_buf_line_count(args.buf)
        if mark[1] > 0 and mark[1] <= lines then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})
