--------------------------------------------------------------------------------
-- Pint formatter module for PHP files
--------------------------------------------------------------------------------

local M = {}

-- Format current buffer with Pint (Laravel PHP formatter)
function M.format()
    local filepath = vim.fn.expand('%:p')
    local filetype = vim.bo.filetype

    if filetype ~= 'php' then
        vim.notify('Pint is only for PHP files', vim.log.levels.WARN)
        return
    end

    if filepath == '' then
        vim.notify('Buffer has no file path', vim.log.levels.ERROR)
        return
    end

    -- Write unsaved edits first: pint formats the file on disk and the buffer
    -- is then reloaded with :edit!, which would discard them (e.g. edits made
    -- within auto-save's debounce delay)
    vim.cmd.update()

    -- Save current cursor position
    local cursor_pos = vim.api.nvim_win_get_cursor(0)

    -- Run Pint formatter (use Mason-installed binary), synchronously
    local pint = vim.fn.stdpath("data") .. "/mason/bin/pint"
    if vim.fn.executable(pint) ~= 1 then
        vim.notify('Pint not found: ' .. pint .. ' (install it with :Mason)', vim.log.levels.ERROR)
        return
    end
    local result = vim.system({ pint, filepath }, { text = true }):wait()

    if result.code == 0 then
        -- Reload buffer to show formatted content
        vim.cmd('edit!')
        -- Restore cursor position (clamped: formatting can remove lines)
        local last_line = vim.api.nvim_buf_line_count(0)
        vim.api.nvim_win_set_cursor(0, { math.min(cursor_pos[1], last_line), cursor_pos[2] })
        vim.notify('Formatted with Pint', vim.log.levels.INFO)
    else
        vim.notify('Pint failed: ' .. result.stdout .. result.stderr, vim.log.levels.ERROR)
    end
end

return M
