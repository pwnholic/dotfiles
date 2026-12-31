local build_timeout_ms = 5 * 60 * 1000

return {
    {
        "saghen/blink.cmp",
        branch = "main",
        version = false, -- Override LazyVim's release tag constraint.
        dependencies = { "saghen/blink.lib" },
        build = function()
            if vim.fn.executable("cargo") == 0 then
                error("blink.cmp: install Rust and Cargo, then run :Lazy build blink.cmp", 0)
            end

            local ok, err = require("blink.cmp").build():pwait(build_timeout_ms)
            if not ok then
                error(("blink.cmp: Rust build failed; retry with :Lazy build blink.cmp\n%s"):format(err), 0)
            end
        end,
        ---@module 'blink.cmp'
        ---@type blink.cmp.Config
        opts = {
            fuzzy = { implementation = "prefer_rust" },
            keymap = {
                ["<C-k>"] = false, -- Keep LazyVim's LSP signature help.
                ["<C-y>"] = { "select_and_accept", "fallback" },
            },
            completion = {
                list = { selection = { preselect = true, auto_insert = true } },
                ghost_text = { enabled = false },
                menu = {
                    draw = {
                        columns = {
                            { "kind_icon" },
                            { "label", "label_description", gap = 1 },
                        },
                    },
                },
            },
        },
    },
}
