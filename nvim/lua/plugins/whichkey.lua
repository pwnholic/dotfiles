local wk = require("which-key")

wk.setup({
  preset = "classic",
  delay = 300,
  win = {
    border = "rounded",
    padding = { 1, 2 },
    title = true,
    title_pos = "center",
  },
  layout = {
    width = { min = 20 },
    spacing = 3,
  },
})

wk.add({
  { "<leader>f", desc = "Find files" },
  { "<leader>F", desc = "Recent files" },
  { "<leader>e", desc = "Open Oil explorer" },
  { "<leader>/", desc = "Live grep" },

  { "<leader>s", group = "Search" },
  { "<leader>sg", desc = "Live grep" },
  { "<leader>sw", desc = "Grep word under cursor" },
  { "<leader>sb", desc = "Buffers" },
  { "<leader>sr", desc = "Resume last search" },
  { "<leader>sh", desc = "Help tags" },
  { "<leader>sk", desc = "Keymaps" },
  { "<leader>sc", desc = "Commands" },
  { "<leader>sd", desc = "Document diagnostics" },
  { "<leader>sD", desc = "Workspace diagnostics" },
  { "<leader>ss", desc = "Document symbols" },
  { "<leader>sS", desc = "Workspace symbols" },

  { "<leader>b", group = "Buffer" },
  { "<leader>bd", desc = "Delete buffer" },
  { "<leader>bD", desc = "Force delete buffer" },

  { "<leader>c", group = "Code" },
  { "<leader>ca", desc = "Code action" },
  { "<leader>cr", desc = "Rename symbol" },
  { "<leader>cf", desc = "Format buffer" },
  { "<leader>cd", desc = "Line diagnostics" },
  { "<leader>ci", desc = "Toggle inlay hints" },

  { "<leader>g", group = "Git" },
  { "<leader>gs", desc = "Stage hunk" },
  { "<leader>gr", desc = "Reset hunk" },
  { "<leader>gS", desc = "Stage buffer" },
  { "<leader>gR", desc = "Reset buffer" },
  { "<leader>gu", desc = "Undo stage hunk" },
  { "<leader>gp", desc = "Preview hunk" },
  { "<leader>gb", desc = "Blame line" },
  { "<leader>gt", desc = "Toggle line blame" },
  { "<leader>gd", desc = "Diff this" },
})
