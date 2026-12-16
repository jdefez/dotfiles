--------------------------------------------------------------------------------
-- lsp configs
--------------------------------------------------------------------------------

vim.lsp.config('lua_ls', {
    cmd = { 'lua-language-server' },
    filetypes = { 'lua' },
    settings = {
        Lua = {
            runtime = {
                version = 'LuaJIT',
            },
            diagnostics = {
                globals = { 'vim' },
            },
            workspace = {
                library = vim.api.nvim_get_runtime_file("", true),
                checkThirdParty = false,
            },
            telemetry = {
                enable = false,
            },
            completion = {
                callSnippet = "Replace"
            },
        },
    },
})

vim.lsp.enable({
    -- "stimulus_ls", -- html + blade
    "jsonls",
    "lemminx", -- xml
    "lua_ls",
    "phpactor",
    "yamlls",
})

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)

        if client == nil then
            return
        end

        if client:supports_method("textDocument/completion") then
            vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
        end

        if client:supports_method("textDocument/inlayHint") then
            vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
        end

        -- 0.13: prefer LSP folding when supported (lua_ls, ...), treesitter
        -- stays the default (options.lua) — phpactor has no foldingRange
        if client:supports_method("textDocument/foldingRange") then
            for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do
                vim.wo[win][0].foldexpr = vim.lsp.foldexpr
                vim.wo[win][0].foldtext = vim.lsp.foldtext
            end
        end
    end,
})

vim.diagnostic.config({
    underline = true,
    virtual_text = false,
    virtual_lines = false,
    float = {
        source = true,
        show_header = true,
        border = 'rounded',
        focusable = false,
    },
    update_in_insert = false,
    severity_sort = false,
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = '💥',
            [vim.diagnostic.severity.WARN] = '⚠️',
            [vim.diagnostic.severity.INFO] = '💡',
            [vim.diagnostic.severity.HINT] = '🤘',
        },
    },
})
