local function gh(repo)
  return "https://github.com/" .. repo
end

vim.pack.add({
  gh("saghen/blink.lib"),
  gh("saghen/blink.cmp"),
  gh("saghen/blink.pairs"),
  gh("saghen/blink.indent"),
  gh("mason-org/mason.nvim"),
  gh("stevearc/conform.nvim"),
  gh("stevearc/oil.nvim"),
  gh("ibhagwan/fzf-lua"),
  gh("nvim-mini/mini.nvim"),
  gh("folke/which-key.nvim"),
  gh("Shatur/neovim-ayu"),
  gh("neovim/nvim-lspconfig"),
  gh("nvim-treesitter/nvim-treesitter"),
  gh("lewis6991/gitsigns.nvim"),
  gh("rafamadriz/friendly-snippets"),
}, { confirm = false, load = true })

-- Setup order matters: plugins that provide capabilities or tools must be
-- initialized before consumers (for example blink.cmp before LSP config).
for _, plugin in ipairs({
  "mason",
  "ui",
  "whichkey",
  "completion",
  "treesitter",
  "lsp",
  "format",
  "finder",
  "explorer",
  "git",
}) do
  require("plugins." .. plugin)
end
