local map = vim.keymap.set

local function fzf(picker)
  return function()
    require("fzf-lua")[picker]()
  end
end

-- Files and explorer
map("n", "<leader>f", fzf("files"), { desc = "Find files" })
map("n", "<leader>F", fzf("oldfiles"), { desc = "Recent files" })
map("n", "<leader>e", "<cmd>Oil<cr>", { desc = "Open Oil explorer" })
map("n", "<leader>/", fzf("live_grep"), { desc = "Live grep" })

-- Search
map("n", "<leader>sg", fzf("live_grep"), { desc = "Live grep" })
map("n", "<leader>sw", fzf("grep_cword"), { desc = "Grep word under cursor" })
map({ "n", "x" }, "<leader>sv", fzf("grep_visual"), { desc = "Grep visual selection" })
map("n", "<leader>sb", fzf("buffers"), { desc = "Buffers" })
map("n", "<leader>sr", fzf("resume"), { desc = "Resume last search" })
map("n", "<leader>sh", fzf("help_tags"), { desc = "Help tags" })
map("n", "<leader>sk", fzf("keymaps"), { desc = "Keymaps" })
map("n", "<leader>sc", fzf("commands"), { desc = "Commands" })
map("n", "<leader>sd", fzf("lsp_document_diagnostics"), { desc = "Document diagnostics" })
map("n", "<leader>sD", fzf("lsp_workspace_diagnostics"), { desc = "Workspace diagnostics" })
map("n", "<leader>ss", fzf("lsp_document_symbols"), { desc = "Document symbols" })
map("n", "<leader>sS", fzf("lsp_workspace_symbols"), { desc = "Workspace symbols" })

-- Buffers
map("n", "<leader>bd", function()
  require("mini.bufremove").delete(0, false)
end, { desc = "Delete buffer" })
map("n", "<leader>bD", function()
  require("mini.bufremove").delete(0, true)
end, { desc = "Force delete buffer" })

-- Diagnostics navigation and code actions
map("n", "[d", function()
  vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "Previous diagnostic" })
map("n", "]d", function()
  vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Next diagnostic" })

map("n", "<leader>cd", function()
  vim.diagnostic.open_float({ border = "rounded", scope = "cursor" })
end, { desc = "Line diagnostics" })

map("n", "<leader>ci", function()
  if not vim.lsp.inlay_hint then
    return
  end
  local bufnr = vim.api.nvim_get_current_buf()
  local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr })
  vim.lsp.inlay_hint.enable(not enabled, { bufnr = bufnr })
  vim.notify("Inlay hints " .. (enabled and "disabled" or "enabled"), vim.log.levels.INFO)
end, { desc = "Toggle inlay hints" })

map({ "n", "x" }, "<leader>cf", function()
  require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "Format buffer" })

-- Window navigation
for _, key in ipairs({ "h", "j", "k", "l" }) do
  map("n", "<C-" .. key .. ">", "<C-w>" .. key, { desc = "Window " .. key })
end

-- Quality-of-life mappings
map("t", "<Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })
