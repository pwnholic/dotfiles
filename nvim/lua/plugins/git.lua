local gs = require("gitsigns")

gs.setup({
  current_line_blame = false,
  current_line_blame_opts = {
    virt_text = true,
    virt_text_pos = "eol",
    delay = 300,
    ignore_whitespace = false,
  },
  preview_config = {
    border = "rounded",
  },
})

local map = vim.keymap.set

local function visual_range()
  return { vim.fn.line("."), vim.fn.line("v") }
end

local function nav_hunk(direction)
  return function()
    if vim.wo.diff then
      vim.cmd.normal({
        args = { direction == "next" and "]c" or "[c" },
        bang = true,
      })
      return
    end
    gs.nav_hunk(direction)
  end
end

map("n", "<leader>gs", gs.stage_hunk, { desc = "Stage hunk" })
map("v", "<leader>gs", function()
  gs.stage_hunk(visual_range())
end, { desc = "Stage hunk" })
map("n", "<leader>gr", gs.reset_hunk, { desc = "Reset hunk" })
map("v", "<leader>gr", function()
  gs.reset_hunk(visual_range())
end, { desc = "Reset hunk" })
map("n", "<leader>gS", gs.stage_buffer, { desc = "Stage buffer" })
map("n", "<leader>gR", gs.reset_buffer, { desc = "Reset buffer" })
map("n", "<leader>gu", gs.undo_stage_hunk, { desc = "Undo stage hunk" })
map("n", "<leader>gp", gs.preview_hunk, { desc = "Preview hunk" })
map("n", "<leader>gb", function()
  gs.blame_line({ full = true })
end, { desc = "Blame line" })
map("n", "<leader>gt", gs.toggle_current_line_blame, { desc = "Toggle line blame" })
map("n", "<leader>gd", gs.diffthis, { desc = "Diff this" })
map("n", "]c", nav_hunk("next"), { desc = "Next git hunk" })
map("n", "[c", nav_hunk("prev"), { desc = "Previous git hunk" })
