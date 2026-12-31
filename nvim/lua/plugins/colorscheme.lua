return {
    { "folke/tokyonight.nvim", enabled = false },
    { "LazyVim/LazyVim", opts = { colorscheme = "ayu" } },
    {
        "Shatur/neovim-ayu",
        lazy = false,
        priority = 1000,
        main = "ayu",
        opts = {
            overrides = function()
                -- Ayu regenerates the palette before each colorscheme change.
                local c = require("ayu.colors")
                local groups = {
                    NormalFloat = { fg = c.fg, bg = c.panel_bg },
                    FloatBorder = { fg = c.ui, bg = c.panel_bg },
                    FloatTitle = { fg = c.accent, bg = c.panel_bg, bold = true },
                    WinSeparator = { fg = c.guide_active },

                    BlinkCmpMenu = { bg = c.panel_bg },
                    BlinkCmpMenuBorder = { fg = c.ui, bg = c.panel_bg },
                    BlinkCmpMenuSelection = { bg = c.selection_bg },
                    BlinkCmpLabel = { fg = c.fg },
                    BlinkCmpLabelMatch = { fg = c.accent, bold = true },
                    BlinkCmpSource = { fg = c.tag },

                    OilDir = { fg = c.entity, bold = true },
                    OilDirHidden = { fg = c.tag },
                    OilHidden = { fg = c.comment },
                    OilLink = { fg = c.regexp },
                    OilCreate = { link = "GitSignsAdd" },
                    OilChange = { link = "GitSignsChange" },
                    OilDelete = { link = "GitSignsDelete" },
                    GitSignsAdd = { fg = c.vcs_added },
                    GitSignsChange = { fg = c.vcs_modified },
                    GitSignsDelete = { fg = c.vcs_removed },

                    SnacksTitle = { fg = c.black, bg = c.accent, bold = true },
                    SnacksPickerTitle = { link = "SnacksTitle" },
                    SnacksInputTitle = { link = "SnacksTitle" },
                    SnacksScratchTitle = { link = "SnacksTitle" },
                    SnacksGhTitle = { link = "SnacksTitle" },
                    SnacksGhScratchTitle = { link = "SnacksTitle" },
                    SnacksNotifierHistoryTitle = { link = "SnacksTitle" },
                    SnacksDashboardTitle = { link = "SnacksTitle" },
                    SnacksDashboardHeader = { fg = c.accent, bg = c.panel_bg, bold = true },
                    SnacksDashboardIcon = { fg = c.entity },
                    SnacksDashboardKey = { fg = c.keyword, bold = true },
                    SnacksPickerMatch = { fg = c.accent, bold = true },
                    SnacksPickerListCursorLine = { bg = c.selection_bg },
                    SnacksIndent = { fg = c.guide_normal },

                    WhichKey = { fg = c.accent, bold = true },
                    WhichKeyGroup = { fg = c.entity },
                    TroubleFilename = { fg = c.entity },
                    TroubleCount = { fg = c.accent, bold = true },
                    GrugFarInputLabel = { fg = c.accent, bold = true },
                    GrugFarResultsPath = { fg = c.entity },
                    LazyH1 = { fg = c.bg, bg = c.accent, bold = true },
                    MasonHeader = { link = "LazyH1" },
                    MasonHighlight = { fg = c.entity },
                }

                for i, color in ipairs({ c.entity, c.constant, c.regexp, c.accent, c.markup, c.string }) do
                    groups["SnacksIndentScope" .. i] = { fg = color, bold = true }
                end

                local levels = {
                    Trace = c.regexp,
                    Debug = c.constant,
                    Info = c.entity,
                    Warn = c.warning,
                    Error = c.markup,
                }
                for level, color in pairs(levels) do
                    groups["SnacksNotifierBorder" .. level] = { fg = color }
                    groups["SnacksNotifierTitle" .. level] = { fg = c.black, bg = color, bold = true }
                end
                return groups
            end,
        },
    },
    { "nvim-lualine/lualine.nvim", opts = { options = { theme = "ayu" } } },
}
