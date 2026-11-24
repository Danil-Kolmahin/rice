vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.termguicolors = false
vim.cmd('syntax enable')

vim.cmd([[
  highlight Normal guibg=none ctermbg=none
  highlight LineNr guibg=none ctermbg=none
  highlight SignColumn guibg=none ctermbg=none
]])

vim.opt.clipboard = "unnamedplus"

vim.o.autocomplete = true
vim.opt.complete:append('o')
vim.opt.completeopt = { 'menuone', 'noselect' }
vim.keymap.set('n', 'gl', vim.diagnostic.open_float)

vim.pack.add{
  { src = 'https://github.com/neovim/nvim-lspconfig' },
  { src = 'https://github.com/lambdalisue/vim-fern' },  -- TODO: remove and switch to ranger integration if possible
  { src = 'https://github.com/mhinz/vim-startify' },
  { src = 'https://github.com/lambdalisue/fern-git-status.vim' },
  { src = 'https://github.com/lewis6991/gitsigns.nvim' },
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter' },
}

vim.lsp.config.bashls = {
  cmd = { 'bash-language-server', 'start' },
  filetypes = { 'bash', 'sh' }
}
vim.lsp.enable('lua_ls')
vim.lsp.enable('bashls')
vim.lsp.enable('ts_ls')
vim.lsp.enable('eslint')
vim.lsp.enable('ansiblels')
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    -- Enable auto-completion. Note: Use CTRL-Y to select an item. |complete_CTRL-Y|
    if client:supports_method('textDocument/completion') then
      -- Optional: trigger autocompletion on EVERY keypress. May be slow!
      -- local chars = {}; for i = 32, 126 do table.insert(chars, string.char(i)) end
      -- client.server_capabilities.completionProvider.triggerCharacters = chars

      vim.lsp.completion.enable(true, client.id, ev.buf, {autotrigger = true})
    end
  end,
})

require("nvim-treesitter").setup({})
require("nvim-treesitter").install({
	"bash",
	"comment",
	"css",
	"diff",
	"dockerfile",
	"gitignore",
	"html",
	"ini",
	"javascript",
	"jsdoc",
	"json",
	-- "jsonc",
	"lua",
	"make",
	"markdown",
	"markdown_inline",
	"nginx",
	"proto",
	"python",
	"query",
	"regex",
	"scss",
	"sql",
	"terraform",
	"toml",
	"tsx",
	"typescript",
	"xml",
	"yaml",
})

-- TODO: rewrite
vim.api.nvim_create_autocmd({ 'BufRead', 'BufNewFile' }, {
  pattern = { '*/playbooks/*.yml', '*/roles/*/tasks/*.yml', '*/roles/*/handlers/*.yml', 'playbook.yml' },
  callback = function()
    vim.bo.filetype = 'yaml.ansible'
  end,
})

vim.g.startify_lists = { -- Only show Sessions and Recent files
  { type = 'sessions',  header = { 'Sessions' } },
  { type = 'files',     header = { 'Recent files' } },
}
vim.g.startify_custom_header = {} -- Remove header text
vim.g.startify_session_number = 10 -- Limit recent sessions count globally
vim.g.startify_files_number = 5 -- Limit recent files count globally
vim.g.startify_enable_special = 0 -- Disable the standard [q] quit entry at the bottom

vim.g['fern#default_hidden'] = 1 -- Show hidden files by default
