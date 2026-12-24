require("ayu").setup({
  mirage = false,
  terminal = true,
})

vim.cmd.colorscheme("ayu")

require("mini.icons").setup()
require("mini.statusline").setup({
  use_icons = true,
})
require("mini.notify").setup()
require("mini.ai").setup({
  n_lines = 500,
})
require("mini.surround").setup()
require("mini.move").setup()
require("mini.bufremove").setup()
