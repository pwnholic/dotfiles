# Neovim configuration

A focused Neovim 0.13+ setup built on native features and `vim.pack`, with
explicit module boundaries and lazy-free startup.

## Requirements

- Neovim 0.13+
- `git`, `curl`, `tar`, `gcc` (for building native plugins)
- `cargo`/`rustc` for building `blink.cmp` and `blink.pairs` native libraries
- `fzf` for `fzf-lua`

Mason automatically installs `goimports`, `gopls`, `lua-language-server`,
`prettier`, `ruff`, `shfmt`, `stylua`, and `tree-sitter-cli` when missing.
`nvim-treesitter` parsers are installed once `tree-sitter-cli` is available.

## Layout

```
init.lua                 entry point and global leaders
lua/core/options.lua     editor options
lua/core/keymaps.lua     global keymaps
lua/core/pack.lua        vim.pack plugin management and setup order
lua/core/autocmds.lua    global autocmds
lua/plugins/             one module per feature
after/ftplugin/          filetype-specific indentation
```

## Plugins

- **Manager:** native `vim.pack` with lockfile
- **UI:** ayu colorscheme, `mini.statusline`, `mini.icons`, `mini.notify`
- **Editing:** `mini.ai`, `mini.surround`, `mini.move`, `mini.bufremove`,
  `blink.pairs`, `blink.indent`
- **Completion:** `blink.cmp` with LSP, path, snippets, and buffer sources
- **LSP:** `lua_ls`, `gopls`, `ruff` (when installed)
- **Formatting:** `conform.nvim` on save; `stylua`, `goimports`/`gofmt`, `ruff`,
  `prettier`, `shfmt`
- **Search:** `fzf-lua`
- **Explorer:** `oil.nvim`
- **Git:** `gitsigns.nvim`
- **Treesitter:** `nvim-treesitter` with highlighting and folding

## Keymaps

Leader is `<Space>`; local leader is `\`.

| Key | Action |
| --- | --- |
| `<leader>f` / `<leader>F` | Find / recent files |
| `<leader>e` | Oil file explorer |
| `<leader>/` | Live grep |
| `<leader>s` | Search group (grep, buffers, help, symbols, diagnostics…) |
| `<leader>bd` / `<leader>bD` | Delete / force delete buffer |
| `<leader>ca` / `<leader>cr` | Code action / rename symbol |
| `<leader>cf` | Format buffer |
| `<leader>cd` | Line diagnostics |
| `<leader>ci` | Toggle inlay hints |
| `<leader>gs` / `<leader>gr` | Stage / reset hunk |
| `<leader>gS` / `<leader>gR` | Stage / reset buffer |
| `<leader>gu` / `<leader>gp` | Undo staged hunk / preview hunk |
| `<leader>gb` / `<leader>gt` | Blame line / toggle line blame |
| `<leader>gd` | Diff this |
| `]c` / `[c` | Next / previous git hunk |
| `[d` / `]d` | Previous / next diagnostic |
| `<C-h/j/k/l>` | Window navigation |

LSP buffers add `gd` (definition), `gD` (declaration), and `K` (hover).
`<leader>sv` greps the visual selection; `<leader>sw` greps the word under the
cursor. Toggle autoformat with `vim.g.autoformat = false` or
`vim.b.autoformat = false`.

## Commands

- `:checkhealth` — verify plugins, LSPs, formatters, and parsers
- `:Mason` — inspect installed Mason tools
- `:Oil` — open the file explorer
- `:ConformInfo` — inspect formatters for the current buffer
- `:checkhealth lsp` — inspect LSP configuration and clients
