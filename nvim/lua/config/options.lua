-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

local opt = vim.opt

opt.shiftwidth = 4
opt.tabstop = 4
opt.softtabstop = -1 -- Follow shiftwidth for Tab and Backspace.
opt.winborder = "single"
opt.cmdheight = 0
opt.confirm = false
opt.autowriteall = true
opt.hidden = true

local g = vim.g
g.lazyvim_python_lsp = "basedpyright"
g.lazyvim_python_ruff = "ruff"
