local blink = require("blink.cmp")

local has_native = blink.library_available()
if not has_native then
  local ok = pcall(function()
    blink.build():pwait(120000)
  end)
  if not ok then
    pcall(function()
      blink.download():pwait(120000)
    end)
  end
  has_native = blink.library_available()
end

blink.setup({
  fuzzy = {
    implementation = has_native and "rust" or "lua",
  },
  keymap = {
    preset = "default",
  },
  completion = {
    documentation = {
      auto_show = true,
      auto_show_delay_ms = 300,
      window = { border = "rounded" },
    },
    ghost_text = {
      enabled = true,
    },
    menu = {
      border = "rounded",
      draw = {
        treesitter = { "lsp" },
      },
    },
  },
  signature = {
    enabled = true,
    window = { border = "rounded" },
  },
  sources = {
    default = { "lsp", "path", "snippets", "buffer" },
  },
})

local pairs = require("blink.pairs")
if not pairs.library_available() then
  local ok = pcall(function()
    pairs.build():pwait(120000)
  end)
  if not ok then
    pcall(function()
      pairs.download():pwait(120000)
    end)
  end
end

if pairs.library_available() then
  pairs.setup()
else
  vim.notify(
    "blink.pairs native library is unavailable; bracket pairing is disabled",
    vim.log.levels.WARN
  )
end

require("blink.indent").setup()
