local function border()
    local value = vim.o.winborder
    if value:find(",", 1, true) then
        return vim.split(value, ",", { plain = true })
    end
    return value ~= "" and value or "none"
end

local function snacks_borders(styles, value)
    -- Snacks falls back to rounded for border=true when winborder is empty or none.
    local names = {
        "help",
        "input",
        "notification",
        "notification_history",
        "scratch",
        "blame_line",
        "lazygit",
        "snacks_image",
    }
    for _, name in ipairs(names) do
        styles[name] = styles[name] or {}
        styles[name].border = value
    end
end

local function sync()
    local value = border()
    require("lazy.core.config").options.ui.border = value
    if vim.fn.exists("+pumborder") == 1 then
        vim.o.pumborder = vim.o.winborder
    end

    local wk = package.loaded["which-key.config"]
    if wk and wk.options then
        wk.options.win.border = value
    end
    if package.loaded.snacks and Snacks.did_setup then
        snacks_borders(Snacks.config.styles, value)
    end
end

return {
    {
        "folke/snacks.nvim",
        init = function()
            sync()
            local group = vim.api.nvim_create_augroup("config_winborder", { clear = true })
            vim.api.nvim_create_autocmd("OptionSet", { group = group, pattern = "winborder", callback = sync })

            -- ConformInfo and Trouble help hardcode rounded borders without a setup option.
            vim.api.nvim_create_autocmd("WinEnter", {
                group = group,
                callback = function()
                    local win = vim.api.nvim_win_get_config(0)
                    if win.relative ~= "" and win.border and (win.border == "rounded" or win.border[1] == "╭") then
                        vim.api.nvim_win_set_config(0, { border = border() })
                    end
                end,
            })
        end,
        opts = function(_, opts)
            opts.styles = opts.styles or {}
            snacks_borders(opts.styles, border())
        end,
    },
    {
        "folke/which-key.nvim",
        opts = function(_, opts)
            opts.win = opts.win or {}
            opts.win.border = border()
        end,
    },
}
