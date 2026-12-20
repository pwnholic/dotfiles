vim.loader.enable(true)

local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.clipboard = "unnamedplus"
opt.winborder = "single"

vim.pack.add({
	"https://github.com/saghen/blink.lib",
	"https://github.com/saghen/blink.cmp",
	"https://github.com/saghen/blink.indent",
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/stevearc/conform.nvim",
	"https://github.com/stevearc/oil.nvim",
	"https://github.com/ibhagwan/fzf-lua",
	"https://github.com/nvim-mini/mini.icons",
})

local cmp = require("blink.cmp")
cmp.build():pwait()
cmp.setup()

require("blink.indent").setup()

require("mason").setup()
local mr = require("mason-registry")
mr.refresh(function()
	for _, tool in ipairs({ "gopls", "stylua", "lua-language-server" }) do
		local p = mr.get_package(tool)
		if not p:is_installed() then
			p:install()
		end
	end
end)

require("conform").setup({
	formatters_by_ft = {
		lua = { "stylua" },
	},
	format_on_save = {
		timeout_ms = 500,
		lsp_format = "fallback",
	},
})

vim.opt.formatexpr = "v:lua.require'conform'.formatexpr()"

vim.api.nvim_create_autocmd("BufWritePre", {
	pattern = "*",
	callback = function(args)
		require("conform").format({ bufnr = args.buf })
	end,
	a,
})

vim.lsp.config.lua_ls = {
	cmd = { "lua-language-server" },
	root_markers = { { ".emmyrc.json", ".luarc.json" }, ".git" },
	filetypes = { "lua" },
	settings = {
		runtime = {
			version = "LuaJIT",
		},
	},
}

vim.lsp.enable({ "lua_ls" })

require("oil").setup()
require("mini.icons").setup()

vim.keymap.set("n", "<Space>e", "<cmd>Oil<cr>")
vim.keymap.set("n", "<Space>f", "<cmd>FzfLua files<cr>")
