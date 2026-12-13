-------------------------------------------------------------------------------
-- Find and move to root directory within a dotfile repository
-------------------------------------------------------------------------------

local M = {}

-- Default configuration

M.project_directories = {}

-- Configure the module with custom settings
function M.configure(opts)
    opts = opts or {}
    M.project_directories = opts.project_directories or M.project_directories
end

-- Find directory in project_directories table by session_name
function M.find_in_table(needle, haystack)
    for _, value in ipairs(haystack) do
        if value.session_name == needle then
            return value.dir
        end
    end
    return nil
end

-- Change to a directory

function M.change_to_directory(path)
    vim.notify('Changing directory to ' .. path, vim.log.levels.INFO)
    vim.cmd('cd ' .. vim.fn.fnameescape(path))
end

-- Find git root directory

function M.find_git_root(buf_dir)
    local git_dir = vim.fs.find('.git', {
        path = buf_dir,
        upward = true,
    })[1]

    if git_dir then
        return vim.fn.fnamemodify(git_dir, ':h')
    end
    return nil
end

-- Main function to find and change to root directory
function M.find_root_dir(session_data)
    local bufnr = vim.api.nvim_get_current_buf()
    local bufname = vim.api.nvim_buf_get_name(bufnr)

    if not bufname or bufname == '' then
        vim.notify('No buffer loaded, cannot determine project root', vim.log.levels.WARN)
        return
    end

    local buf_dir = vim.fn.fnamemodify(bufname, ':h')
    local root_dir = M.find_git_root(buf_dir)

    if not root_dir then
        vim.notify('No .git directory found, keeping current directory', vim.log.levels.WARN)
        return
    end

    local dir_name = vim.fn.fnamemodify(root_dir, ':t')

    -- Special handling for dotfiles directory
    if dir_name == 'dotfiles' then
        local path = M.find_in_table(session_data.name, M.project_directories)
        if path then
            M.change_to_directory(path)
            return
        end
    end

    M.change_to_directory(root_dir)
end

return M
