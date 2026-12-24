local blink = require("blink.cmp")

vim.lsp.config("*", {
  capabilities = blink.get_lsp_capabilities({}, true),
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      completion = {
        callSnippet = "Replace",
      },
      diagnostics = {
        globals = { "vim" },
      },
      hint = {
        enable = true,
      },
      telemetry = {
        enable = false,
      },
    },
  },
})

vim.lsp.config("gopls", {
  settings = {
    gopls = {
      analyses = {
        unusedparams = true,
        shadow = true,
      },
      completeUnimported = true,
      gofumpt = false,
      staticcheck = true,
      usePlaceholders = true,
    },
  },
})

local ruff_enabled = vim.fn.executable("ruff") == 1
local servers = { "lua_ls", "gopls" }
if ruff_enabled then
  table.insert(servers, "ruff")
end
vim.lsp.enable(servers)

vim.diagnostic.config({
  virtual_text = {
    spacing = 4,
    source = "if_many",
  },
  severity_sort = true,
  float = {
    border = "rounded",
    source = true,
  },
  underline = true,
  signs = true,
  update_in_insert = false,
})

local group = vim.api.nvim_create_augroup("LspConfig", { clear = true })

vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = "MasonPackageInstalled",
  desc = "Enable ruff after Mason installs it",
  callback = function(args)
    if not ruff_enabled and args.data and args.data.name == "ruff" then
      ruff_enabled = true
      vim.lsp.enable("ruff")
    end
  end,
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  desc = "Configure LSP keymaps and inlay hints for attached buffers",
  callback = function(args)
    local bufnr = args.buf
    local function map(lhs, rhs, desc, modes)
      vim.keymap.set(modes or "n", lhs, rhs, {
        buffer = bufnr,
        desc = desc,
      })
    end

    map("gd", vim.lsp.buf.definition, "Go to definition")
    map("gD", vim.lsp.buf.declaration, "Go to declaration")
    map("K", vim.lsp.buf.hover, "Hover documentation")
    map("<leader>ca", vim.lsp.buf.code_action, "Code action", { "n", "x" })
    map("<leader>cr", vim.lsp.buf.rename, "Rename symbol")

    pcall(vim.lsp.inlay_hint.enable, true, { bufnr = bufnr })
  end,
})
