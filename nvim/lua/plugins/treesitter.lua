local ts = require("nvim-treesitter")
local parsers = {
  "bash",
  "c",
  "comment",
  "diff",
  "gitcommit",
  "go",
  "gomod",
  "gowork",
  "json",
  "lua",
  "markdown",
  "markdown_inline",
  "python",
  "query",
  "regex",
  "toml",
  "vim",
  "vimdoc",
  "yaml",
}

ts.setup({
  install_dir = vim.fn.stdpath("data") .. "/site",
})

local parser_install_attempted = false

local function missing_parsers()
  local ok, installed = pcall(ts.get_installed)
  if not ok then
    return parsers
  end
  local have = {}
  for _, lang in ipairs(installed) do
    have[lang] = true
  end
  local missing = {}
  for _, lang in ipairs(parsers) do
    if not have[lang] then
      missing[#missing + 1] = lang
    end
  end
  return missing
end

local function ensure_parsers()
  if parser_install_attempted or vim.fn.executable("tree-sitter") ~= 1 then
    return
  end
  local missing = missing_parsers()
  if #missing == 0 then
    return
  end
  parser_install_attempted = true
  local ok, err = pcall(ts.install, missing)
  if not ok then
    parser_install_attempted = false
    vim.schedule(function()
      vim.notify("Failed to install tree-sitter parsers: " .. tostring(err), vim.log.levels.WARN)
    end)
  end
end

local group = vim.api.nvim_create_augroup("TreesitterConfig", { clear = true })

vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = "MasonPackageInstalled",
  desc = "Install tree-sitter parsers after the CLI becomes available",
  callback = function(args)
    if args.data and args.data.name == "tree-sitter-cli" then
      ensure_parsers()
    end
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  desc = "Start tree-sitter highlighting and folding when a parser exists",
  callback = function(args)
    local buf = args.buf
    if vim.b[buf].bigfile or vim.bo[buf].buftype ~= "" then
      return
    end
    local filetype = vim.bo[buf].filetype
    local lang = vim.treesitter.language.get_lang(filetype) or filetype
    local ok = pcall(vim.treesitter.start, buf, lang)
    if ok and vim.api.nvim_get_current_buf() == buf then
      vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
      vim.wo.foldmethod = "expr"
    end
  end,
})

-- On the first launch after installing tree-sitter-cli, parsers may already be
-- available from a previous session.
vim.schedule(ensure_parsers)
