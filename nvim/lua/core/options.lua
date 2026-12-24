local opt = vim.opt

-- General behavior
vim.g.autoformat = true

opt.background = "dark"
opt.termguicolors = true
opt.mouse = "a"
opt.clipboard = "unnamedplus"
opt.hidden = true
opt.autoread = true
opt.autowrite = false
opt.confirm = true

-- UI
opt.number = true
opt.relativenumber = true
opt.numberwidth = 4
opt.signcolumn = "yes"
opt.cursorline = true
opt.winborder = "rounded"
opt.showmode = false
opt.laststatus = 3
opt.showtabline = 1
opt.cmdheight = 1
opt.splitright = true
opt.splitbelow = true
opt.splitkeep = "screen"
opt.wrap = false
opt.linebreak = true
opt.breakindent = true
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.smoothscroll = true
opt.jumpoptions = "view"
opt.list = true
opt.listchars = {
  tab = "  ",
  trail = "·",
  nbsp = "␣",
  extends = "›",
  precedes = "‹",
}
opt.fillchars:append({ eob = " " })
opt.showbreak = "↪ "

-- Editing
opt.timeoutlen = 300
opt.ttimeoutlen = 10
opt.updatetime = 200
opt.undofile = true
opt.undolevels = 10000
local undodir = vim.fn.stdpath("state") .. "/undo"
vim.fn.mkdir(undodir, "p")
opt.undodir = undodir
opt.swapfile = false
opt.backup = false
opt.writebackup = false
opt.fileencoding = "utf-8"

-- Indentation (2 spaces by default; filetype overrides in after/ftplugin)
opt.expandtab = true
opt.tabstop = 2
opt.shiftwidth = 2
opt.softtabstop = 2
opt.shiftround = true
opt.autoindent = true
opt.smartindent = true
opt.copyindent = true
opt.preserveindent = true
opt.formatoptions:remove({ "o" })

-- Search and replace
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true
opt.inccommand = "split"
opt.wrapscan = true

-- Completion
opt.completeopt = { "menu", "menuone", "noselect" }
opt.pumheight = 12
opt.wildmode = "longest:full,full"
opt.wildoptions = "pum,tagfile"

-- Navigation and folding
opt.whichwrap:append("<>[]hl")
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.diffopt:append("linematch:60")

-- Spell checking
opt.spell = false
opt.spelllang = { "en" }
