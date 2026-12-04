--------------------------------------------------------------------------------
-- Heritage Themes
--------------------------------------------------------------------------------

-- Ainu:	heritage-ainu-kaparamip-dark, heritage-ainu-attus-light
-- Aizome:	heritage-aizome-kachi-dark, heritage-aizome-kamenozoki-light
-- Bengal:	heritage-bengal-baluchari-dark, heritage-bengal-laal-paar-light
-- Danqing:	heritage-danqing-ink-dark, heritage-danqing-paper-light
-- Edo:	heritage-edo-cha-dark, heritage-edo-nezumi-light
-- Gujarat:	heritage-gujarat-navratri-dark, heritage-gujarat-rann-light
-- Hmong:	heritage-hmong-batik-dark, heritage-hmong-hemp-light
-- Holi:	heritage-holi-night, heritage-holi-day
-- Kalaallisuut:	heritage-kalaallisuut-qernertoq-dark, heritage-kalaallisuut-qaqortoq-light
-- Kalamkari:	heritage-kalamkari-indigo-dark, heritage-kalamkari-cotton-light
-- Kashubia:	heritage-kashubia-zemia-dark, heritage-kashubia-niebo-light
-- Kerala:	heritage-kerala-backwaters-dark, heritage-kerala-kasavu-light
-- Łowicz:	heritage-lowicz-wycinanka-dark, heritage-lowicz-kodra-light
-- Maramureș:	heritage-maramures-zadie-dark, heritage-maramures-canepa-light
-- Maya:	heritage-maya-corte-dark, heritage-maya-huipil-light
-- Morocco:	heritage-morocco-majorelle-dark, heritage-morocco-marrakech-dark, heritage-morocco-zellige-dark
-- Mudhif:	heritage-mudhif-qir-dark, heritage-mudhif-qasab-light
-- Mughal:	heritage-mughal-night, heritage-mughal-wasli-light
-- Ndebele:	heritage-ndebele-nzima-dark, heritage-ndebele-mhlophe-light
-- Peru:	heritage-peru-kulli-dark, heritage-peru-puka-dark
-- Podhale:	heritage-podhale-klobuk-dark, heritage-podhale-sukno-light
-- Punjab:	heritage-punjab-phulkari-dark, heritage-punjab-basant-light
-- Rajasthan:	heritage-rajasthan-blue-city-dark, heritage-rajasthan-pink-city-light
-- Sardinia:	heritage-sardinia-orbace-dark, heritage-sardinia-camisa-light
-- Shaker:	heritage-shaker-prussian-dark, heritage-shaker-plaster-light
-- Shuimo:	heritage-shuimo-night, heritage-shuimo-day
-- Tamil:	heritage-tamil-kolam-dark, heritage-tamil-olai-light
-- Wixárika:	heritage-wixarika-haramara-dark, heritage-wixarika-wirikuta-light
-- Wuxing:	heritage-wuxing-night, heritage-wuxing-day
-- Yolŋu:	heritage-yolngu-galawu-dark, heritage-yolngu-gapan-light
-- Zalipie:	heritage-zalipie-sadza-dark, heritage-zalipie-wapno-light
-- Złotnica:	heritage-zlotnica-aksamit-dark, heritage-zlotnica-plotno-light

local cmd = vim.cmd

cmd("hi DiagnosticUnderlineError gui=undercurl")
cmd("hi DiagnosticUnderlineWarn gui=undercurl")

-- vim.api.nvim_create_autocmd("ColorScheme", {
--   pattern = "heritage-*",
--   callback = function()
--     vim.api.nvim_set_hl(0, "Comment", { fg = "#808080", italic = true })
--   end,
-- })

vim.pack.add({
    { src = "https://github.com/heritage-themes/heritage-themes.nvim" },
})

cmd.colorscheme "heritage-bengal-laal-paar-light"
