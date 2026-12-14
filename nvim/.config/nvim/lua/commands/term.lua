--------------------------------------------------------------------------------
-- Terminal commands
--------------------------------------------------------------------------------

-- NOTE:
-- Opens a terminal in an individual split (horizontally or vertically).
--  If the terminal buffer is already open, it will be reused
-- In normal mode:
--  - `q` closes the terminal.
--  - `t` toggles off the terminal without closing the buffer.

-- TODO:
-- - [?] handle both a command argument and an optional split argument

-- @return integer|nil
local find_terminal_buffer = function()
    local bufs = vim.api.nvim_list_bufs()

    for _, buf in ipairs(bufs) do
        if vim.api.nvim_buf_get_name(buf):match('^term://')
            and vim.api.nvim_buf_is_valid(buf)
        then
            return buf
        end
    end

    return nil
end

-- @return table
local filter_options = function(ArgLead)
    return vim.tbl_filter(function(opt)
        return vim.startswith(opt, ArgLead)
    end, { 'horizontal', 'vertical' })
end

vim.api.nvim_create_user_command(
    'Term',
    function(opts)
        local split = 'vsplit'
        if opts.fargs[1] == 'horizontal' then
            split = 'split'
        end

        local term_buff_id = find_terminal_buffer()

        if term_buff_id == nil then
            vim.cmd(split .. ' | terminal')
            term_buff_id = vim.api.nvim_get_current_buf()
        else
            vim.api.nvim_open_win(term_buff_id, true, {
                vertical = split == 'vsplit',
            })
        end

        vim.api.nvim_win_set_cursor(0, { 1, 0 })
        vim.api.nvim_feedkeys('i', 'n', false)

        vim.cmd('setlocal colorcolumn=""')

        -- pinned: survives :only (0.13 'winpinned')
        vim.wo.winpinned = true

        local map = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buf = term_buff_id, silent = true, desc = desc })
        end

        -- Toggle terminal
        map('n', 't', [[:q<CR>]], 'Toggle terminal')
        map('t', '<C-t>', [[<C-\><C-n>:q<CR>]], 'Toggle terminal')

        -- Esc and jump
        map('t', '<C-h>', [[<C-\><C-n><C-w>h]], 'To left split')
        map('t', '<C-k>', [[<C-\><C-n><C-w>k]], 'To top split')

        -- Close terminal
        map('n', 'x', [[:bdelete!<CR>]], 'Close terminal')
        map('t', '<C-x>', [[<C-\><C-n>:bdelete!<CR>]], 'Close terminal')
    end,
    {
        desc = 'Open a terminal buffer',
        nargs = '?',
        complete = filter_options,
    }
)
