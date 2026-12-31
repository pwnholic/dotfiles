local scopes = {}
for i = 1, 6 do
    scopes[i] = "SnacksIndentScope" .. i
end

return {
    {
        "folke/snacks.nvim",
        opts = {
            dashboard = { formats = { title = { "%s", align = "center" } } },
            indent = {
                indent = { char = "▏" },
                scope = {
                    char = "▏",
                    hl = scopes,
                    only_current = true,
                },
                animate = {
                    style = "out",
                    easing = "outCubic",
                    duration = { step = 12, total = 160 },
                },
            },
            picker = {
                layout = { preset = "ivy" },
                layouts = { ivy = { preview = "main", layout = { title_pos = "center" } } },
                -- These sources set their own layout after the global preset.
                sources = {
                    command_history = { layout = { preset = "ivy" } },
                    explorer = { layout = { preset = "ivy", preview = "main" } },
                    gh_actions = { layout = "ivy" },
                    gh_labels = { layout = "ivy" },
                    gh_reactions = { layout = "ivy" },
                    icons = { layout = { preset = "ivy" } },
                    search_history = { layout = { preset = "ivy" } },
                    select = {
                        layout = { preset = "ivy" },
                        kinds = {
                            sidekick_cli = { layout = { preview = false } },
                        },
                    },
                    spelling = { layout = { preset = "ivy" } },
                },
            },
        },
    },
}
