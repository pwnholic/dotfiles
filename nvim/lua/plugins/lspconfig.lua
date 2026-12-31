local icons = require("lazyvim.config").icons.diagnostics
local severity = vim.diagnostic.severity

return {
    {
        "neovim/nvim-lspconfig",
        opts = {
            diagnostics = {
                underline = { severity = { min = severity.WARN } },
                virtual_text = {
                    current_line = false,
                    severity = { min = severity.WARN },
                    prefix = "icons",
                    spacing = 2,
                    source = false,
                    format = function(diagnostic)
                        return diagnostic.message:match("^[^\r\n]+")
                    end,
                },
                virtual_lines = {
                    current_line = true,
                    source = "if_many",
                    overflow = "wrap",
                },
                float = {
                    header = "",
                    source = true,
                    title = " Diagnostics ",
                    title_pos = "center",
                    prefix = function(diagnostic)
                        local name = severity[diagnostic.severity]:lower():gsub("^%l", string.upper)
                        return icons[name], "Diagnostic" .. name
                    end,
                },
            },
        },
    },
}
