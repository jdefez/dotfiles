
--------------------------------------------------------------------------------
-- Lumina
--------------------------------------------------------------------------------

local cmd = vim.cmd

cmd("hi statusline guibg=NONE")
cmd("hi DiagnosticUnderlineError gui=undercurl")
cmd("hi DiagnosticUnderlineWarn gui=undercurl")

vim.pack.add({
    {
        src = "https://github.com/RazikSF/lumina-themes",
    },
})

-- Flavors:
--
-- rayleigh
-- cherenkov
-- quartz
-- olive
-- dusk
-- oxblood
-- lagoon
-- ember
-- canopy
-- harbor
-- espresso
-- aurora
-- parchment
-- nebula
-- polaire
-- vitrail


-- cmd.colorscheme "lumina-rayleigh-light"
cmd.colorscheme "lumina-quartz-light"
