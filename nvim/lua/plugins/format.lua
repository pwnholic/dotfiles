local conform = require("conform")

local go_formatters = vim.fn.executable("goimports") == 1 and { "goimports" } or { "gofmt" }

conform.setup({
  formatters_by_ft = {
    bash = { "shfmt" },
    sh = { "shfmt" },
    css = { "prettier" },
    go = go_formatters,
    html = { "prettier" },
    json = { "prettier" },
    jsonc = { "prettier" },
    lua = { "stylua" },
    markdown = { "prettier" },
    python = { "ruff_organize_imports", "ruff_format" },
    scss = { "prettier" },
    yaml = { "prettier" },
  },
  default_format_opts = {
    lsp_format = "fallback",
  },
  format_on_save = function(bufnr)
    if vim.g.autoformat == false or vim.b[bufnr].autoformat == false or vim.b[bufnr].bigfile then
      return nil
    end
    return {
      timeout_ms = 1000,
      lsp_format = "fallback",
    }
  end,
  notify_on_error = true,
})

vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
