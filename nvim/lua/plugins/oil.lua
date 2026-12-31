local function open_root()
    require("oil").open(LazyVim.root())
end

local function open_cwd()
    require("oil").open(vim.fn.getcwd())
end

local function oil_terminal(opts)
    local dir = require("oil").get_current_dir()
    if not dir or vim.fn.isdirectory(dir) == 0 then
        vim.notify("Oil: terminal requires an existing local directory", vim.log.levels.WARN)
        return
    end

    -- Snacks reuses terminals by cwd, so navigating back restores the previous shell.
    local open = opts and opts.focus and Snacks.terminal.focus or Snacks.terminal.toggle
    open(nil, { cwd = vim.fs.normalize(dir, { expand_env = false }) })
end

return {
    {
        "folke/snacks.nvim",
        opts = { explorer = { enabled = false } },
        keys = {
            { "<leader>e", false },
            { "<leader>E", false },
            { "<leader>fe", false },
            { "<leader>fE", false },
        },
    },
    {
        "stevearc/oil.nvim",
        lazy = false,
        dependencies = { "nvim-mini/mini.icons" },
        ---@module 'oil'
        ---@type oil.SetupOpts
        opts = {
            default_file_explorer = true,
            delete_to_trash = true,
            skip_confirm_for_simple_edits = true,
            win_options = { number = false, relativenumber = false, statuscolumn = "" },
            view_options = { show_hidden = true },
            keymaps = {
                ["<leader>ft"] = { oil_terminal, mode = "n", desc = "Terminal (Oil Dir)" },
                ["<leader>fT"] = { oil_terminal, mode = "n", desc = "Terminal (Oil Dir)" },
                ["<C-/>"] = { oil_terminal, mode = "n", opts = { focus = true }, desc = "Terminal (Oil Dir)" },
                ["<C-_>"] = { oil_terminal, mode = "n", opts = { focus = true }, desc = "which_key_ignore" },
            },
        },
        keys = {
            { "-", "<cmd>Oil<cr>", desc = "Oil (Parent Directory)" },
            { "<leader>e", "<cmd>Oil<cr>", desc = "Oil" },
            { "<leader>E", open_cwd, desc = "Oil (cwd)" },
            { "<leader>fe", open_root, desc = "Oil (Root Dir)" },
            { "<leader>fE", open_cwd, desc = "Oil (cwd)" },
        },
    },
}
