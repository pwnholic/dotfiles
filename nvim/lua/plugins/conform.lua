return {
    {
        "stevearc/conform.nvim",
        opts = {
            formatters_by_ft = {
                luau = { "stylua_luau" },
            },
            formatters = {
                stylua_luau = {
                    inherit = "stylua",
                    prepend_args = { "--syntax", "Luau" },
                },
            },
        },
    },
}
