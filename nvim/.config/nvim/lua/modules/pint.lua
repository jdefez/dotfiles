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

    -- Run Pint formatter (use Mason-installed binary)
    local pint_cmd = vim.fn.stdpath("data") .. "/mason/bin/pint " .. vim.fn.shellescape(filepath)
    local result = vim.fn.system(pint_cmd)
    local exit_code = vim.v.shell_error

    if exit_code == 0 then
        -- Reload buffer to show formatted content
        vim.cmd('edit!')
        -- Restore cursor position (clamped: formatting can remove lines)
        local last_line = vim.api.nvim_buf_line_count(0)
        vim.api.nvim_win_set_cursor(0, { math.min(cursor_pos[1], last_line), cursor_pos[2] })
        vim.notify('Formatted with Pint', vim.log.levels.INFO)
    else
        vim.notify('Pint failed: ' .. result, vim.log.levels.ERROR)
    end
end

return M
