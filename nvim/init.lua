vim.loader.enable(true)

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("core.options")
require("core.keymaps")
require("core.pack")
require("core.autocmds")
