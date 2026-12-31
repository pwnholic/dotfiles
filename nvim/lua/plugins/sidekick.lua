return {
    {
        "neovim/nvim-lspconfig",
        opts = { servers = { copilot = { enabled = false } } },
    },
    {
        "folke/sidekick.nvim",
        opts = {
            nes = { enabled = false },
            copilot = { status = { enabled = false } },
            cli = {
                tools = {
                    omp = {
                        cmd = { "omp" },
                        is_proc = [[\<omp\>]],
                        resume = { "--resume" },
                        continue = { "--continue" },
                        native_scroll = false,
                    },
                },
            },
        },
        config = function(_, opts)
            require("sidekick").setup(opts)
            -- Sidekick merges built-in tools during setup, including Copilot CLI.
            require("sidekick.config").cli.tools.copilot = nil

            -- LazyVim's extra registers these even when NES is disabled.
            LazyVim.cmp.actions.ai_nes = nil
            if vim.fn.maparg("<leader>uN", "n", false, true).desc == "Toggle Sidekick NES" then
                vim.keymap.del("n", "<leader>uN")
            end
        end,
        keys = {
            { "<Tab>", false, mode = "n" },
            {
                "<leader>aa",
                function()
                    require("sidekick.cli").toggle({ name = "omp", focus = true })
                end,
                desc = "Toggle OMP",
            },
        },
    },
}
