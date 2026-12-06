-- lua/config/dap.lua

local loaded = false

local function load_go_dap(bufnr)
	-- Load plugins only once
	if not loaded then
		vim.cmd.packadd("nvim-dap")
		vim.cmd.packadd("nvim-dap-go")

		require("dap-go").setup()

		loaded = true
	end

	-- Set buffer-local keybindings every time
	local dap = require("dap")

	local opts = {
		buffer = bufnr,
		silent = true,
		noremap = true,
	}
	vim.keymap.set("n", "<F5>", dap.continue, opts)
	vim.keymap.set("n", "<F10>", dap.step_over, opts)
	vim.keymap.set("n", "<F11>", dap.step_into, opts)
	vim.keymap.set("n", "<F12>", dap.step_out, opts)

	vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, opts)

	vim.keymap.set("n", "<leader>dus", function()
		local widgets = require("dap.ui.widgets")
		local sidebar = widgets.sidebar(widgets.scopes)
		sidebar.open()
		vim.cmd("wincmd H")
	end, opts)

	vim.keymap.set("n", "<leader>dgt", function()
		require('dap-go').debug_test()
	end, opts)
	vim.keymap.set("n", "<leader>dgl", function()
		require('dap-go').debug_last()
	end, opts)

	vim.keymap.set("n", "<leader>dus", function()
		local old_splitright = vim.o.splitright
		vim.o.splitright = false

		local widgets = require("dap.ui.widgets")
		local sidebar = widgets.sidebar(widgets.scopes)
		sidebar.open()

		vim.o.splitright = old_splitright
	end, opts)
	vim.keymap.set("n", "<leader>dr", dap.repl.open, opts)
end

-- Automatically load when opening a Go buffer
vim.api.nvim_create_autocmd("FileType", {
	pattern = "go",
	callback = function(ev)
		load_go_dap(ev.buf)
	end,
})
-- Allow manual loading
vim.api.nvim_create_user_command("GoDapLoad", function()
	load_go_dap(vim.api.nvim_get_current_buf())
end, {
	desc = "Load Go debugger",
})
vim.api.nvim_create_user_command("GoDapLoad", function()
	load_go_dap(vim.api.nvim_get_current_buf())
end, {
	desc = "Load Go debugger",
})
