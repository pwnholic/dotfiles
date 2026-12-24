local augroup = vim.api.nvim_create_augroup("CoreAutocmds", { clear = true })

-- Highlight yanked text (Neovim 0.13+ API).
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup,
  desc = "Briefly highlight yanked text",
  callback = function()
    vim.hl.hl_op({ timeout = 200 })
  end,
})

-- Restore the cursor to the last known position when reopening a file.
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup,
  desc = "Restore last cursor position",
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    local line_count = vim.api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= line_count then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Create missing parent directories when saving a new file.
vim.api.nvim_create_autocmd("BufWritePre", {
  group = augroup,
  desc = "Create parent directories for new files",
  callback = function(args)
    if vim.bo[args.buf].buftype ~= "" then
      return
    end
    local name = vim.api.nvim_buf_get_name(args.buf)
    if name == "" then
      return
    end
    local dir = vim.fs.dirname(name)
    if dir and vim.fn.isdirectory(dir) == 0 then
      vim.fn.mkdir(dir, "p")
    end
  end,
})

-- Keep split layouts tidy and reload files changed on disk.
vim.api.nvim_create_autocmd("VimResized", {
  group = augroup,
  desc = "Equalize splits after resize",
  command = "tabdo wincmd =",
})

vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = augroup,
  desc = "Reload files changed outside Neovim",
  command = "checktime",
})

-- Terminal buffers don't need line numbers or signs.
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = "terminal",
  desc = "Clean up terminal buffer appearance",
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.opt_local.signcolumn = "no"
    vim.opt_local.list = false
  end,
})

-- Detect large files early so expensive features can opt out.
vim.api.nvim_create_autocmd("BufReadPre", {
  group = augroup,
  desc = "Detect large files",
  callback = function(args)
    if args.file == "" then
      return
    end
    local ok, stat = pcall(vim.uv.fs_stat, args.file)
    if not ok or not stat or stat.type ~= "file" or stat.size <= 1.5 * 1024 * 1024 then
      return
    end
    vim.b[args.buf].bigfile = true
    vim.b[args.buf].autoformat = false
    vim.bo[args.buf].swapfile = false
    vim.bo[args.buf].undofile = false
  end,
})
