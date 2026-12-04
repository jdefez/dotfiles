vim.pack.add({
    { src = "https://github.com/tanmaymanojgandhi/circadia" },
})

-- circadia's Neovim module lives under ports/neovim/lua, not the repo root,
-- so it isn't picked up by vim.pack's runtimepath handling on its own.
local function plugin_path(name)
    for _, plugin in ipairs(vim.pack.get()) do
        if plugin.spec.name == name then
            return plugin.path
        end
    end
end

local circadia_path = plugin_path("circadia")
if circadia_path then
    local port_lua = vim.fs.joinpath(circadia_path, "ports", "neovim", "lua")
    package.path = package.path
        .. ";" .. vim.fs.joinpath(port_lua, "?.lua")
        .. ";" .. vim.fs.joinpath(port_lua, "?", "init.lua")
end

require("circadia").setup({ mode = "light" })

vim.cmd.colorscheme("circadia-light")
