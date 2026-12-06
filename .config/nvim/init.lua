vim.opt.winborder = "rounded"
vim.opt.number = true
vim.opt.wrap = false
vim.o.signcolumn = "yes"
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.swapfile = false
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.termguicolors = true
vim.opt.smartindent = true
vim.opt.clipboard = "unnamedplus"
vim.opt.splitright = true
vim.g.mapleader = " "

require "mini.pick".setup()
require("config.dap")
require("config.snippets").setup()
require("nvim-treesitter").setup({
	install_dir = vim.fn.stdpath("data") .. "/site",
	auto_install = false,
	highlight = {
		enable = true,
		disable = function(lang, buf)
			local max_filesize = 100 * 1024 -- 100 KB
			local ok, stats = pcall(vim.loop.fs_stat, vim.api.nvim_buf_get_name(buf))
			if ok and stats and stats.size > max_filesize then
				return true
			end
		end,
		additional_vim_regex_highlighting = false,
	},
})



local map = vim.keymap.set
map('n', '<leader>o', ':update<CR> :source<CR>')
map('n', '<leader>w', ':write<CR>')
map('n', '<leader>q', ':quit<CR>')
map('n', '<leader>lf', vim.lsp.buf.format)
map('n', '<leader>f', ":Pick files<CR>")
map('n', '<leader>fw', ":Pick grep_live<CR>")
map("n", "<Esc>", "<cmd>nohlsearch<CR>", {
    desc = "Clear search highlight",
})
map("n", "<leader>e", vim.diagnostic.open_float, {
	desc = "Show diagnostic message",
})

vim.cmd.colorscheme('vague')
vim.lsp.enable({ "lua_ls", "gopls" })

dofile(vim.fn.stdpath("config") .. "/config/go.lua")

vim.api.nvim_create_autocmd('LspAttach', {
	callback = function(ev)
		local buf = ev.buf
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if client:supports_method('textDocument/completion') then
			vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
		end
		vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { buffer = buf, desc = '[G]oto [D]efinition' })
		vim.keymap.set('n', 'gr', vim.lsp.buf.references, { buffer = buf, desc = '[G]oto [R]eferences' })
	end,
})
vim.cmd("set completeopt+=noselect")
vim.api.nvim_create_autocmd('FileType', {
	pattern = 'qf',
	callback = function()
		vim.keymap.set('n', '<CR>', '<CR><cmd>cclose<CR>', {
			buffer = true,
			remap = true,
		})
	end,
})

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.highlight.on_yank()`
vim.api.nvim_set_hl(0, "YankHighlight", {
	bg = "#3D3820",
	fg = "#FFD700",
	bold = true,
})
vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
	callback = function()
		vim.highlight.on_yank({
			higroup = "YankHighlight",
			timeout = 250,
		})
	end,
})
