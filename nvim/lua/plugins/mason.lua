local registry = require("mason-registry")

local ensure_installed = {
  "goimports",
  "gopls",
  "lua-language-server",
  "prettier",
  "ruff",
  "shfmt",
  "rust-analyzer",
  "stylua",
  "tree-sitter-cli",
}

local function install_missing()
  for _, name in ipairs(ensure_installed) do
    local ok, pkg = pcall(registry.get_package, name)
    if not ok or not pkg then
      vim.notify("Mason package not found: " .. name, vim.log.levels.WARN)
    elseif not pkg:is_installed() then
      pkg:install(nil, function(success, err)
        vim.schedule(function()
          if success then
            vim.api.nvim_exec_autocmds("User", {
              pattern = "MasonPackageInstalled",
              data = { name = name },
            })
          else
            vim.notify(
              ("Failed to install Mason package %s: %s"):format(name, tostring(err)),
              vim.log.levels.ERROR
            )
          end
        end)
      end)
    end
  end
end

require("mason").setup({
  ui = {
    border = "rounded",
  },
})

registry.refresh(function()
  vim.schedule(install_missing)
end)
