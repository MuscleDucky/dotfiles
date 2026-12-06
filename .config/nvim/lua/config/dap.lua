
-- lua/config/dap.lua

local M = {}

local loaded = false

-- Load DAP plugins once
local function ensure_loaded()
    if loaded then
        return
    end

    vim.cmd.packadd("nvim-dap")
    vim.cmd.packadd("nvim-dap-go")

    require("dap-go").setup()

    loaded = true
end

-- Open scopes sidebar on the left
local function open_scopes()
    local old_splitright = vim.o.splitright

    local ok, err = pcall(function()
        vim.o.splitright = false

        local widgets = require("dap.ui.widgets")
        local sidebar = widgets.sidebar(widgets.scopes)
        sidebar.open()
    end)

    vim.o.splitright = old_splitright

    if not ok then
        vim.notify(
            "Could not open DAP scopes: " .. tostring(err),
            vim.log.levels.ERROR
        )
    end
end

-- Set mappings for a specific buffer
local function set_keymaps(bufnr)
    if not vim.api.nvim_buf_is_valid(bufnr) then
        return
    end

    local dap = require("dap")
    local dap_go = require("dap-go")

    local opts = {
        buffer = bufnr,
        silent = true,
        noremap = true,
        desc = "Go DAP",
    }

    -- Debug controls
    vim.keymap.set("n", "<F5>", dap.continue, opts)
    vim.keymap.set("n", "<F10>", dap.step_over, opts)
    vim.keymap.set("n", "<F11>", dap.step_into, opts)
    vim.keymap.set("n", "<F12>", dap.step_out, opts)

    -- Breakpoints
    vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, opts)

    -- Scopes sidebar
    vim.keymap.set("n", "<leader>dus", open_scopes, opts)

    -- Go tests
   -- Debug test under cursor
vim.keymap.set("n", "<leader>dgt", function()
    local filename = vim.api.nvim_buf_get_name(0)

    if not filename:match("_test%.go$") then
        vim.notify("Open a *_test.go file first", vim.log.levels.WARN)
        return
    end

    require("dap-go").debug_test()
end, opts)

-- Debug last test
vim.keymap.set("n", "<leader>dgl", function()
    require("dap-go").debug_last_test()
end, opts)
    -- REPL
    vim.keymap.set("n", "<leader>dr", dap.repl.open, opts)
end

-- Main loader
function M.load(bufnr)
    bufnr = bufnr or vim.api.nvim_get_current_buf()

    if not vim.api.nvim_buf_is_valid(bufnr) then
        return
    end

    ensure_loaded()
    set_keymaps(bufnr)
end

-- Automatically load for every Go buffer
local group = vim.api.nvim_create_augroup("GoDap", {
    clear = true,
})

vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "go",
    callback = function(ev)
        M.load(ev.buf)
    end,
})

-- Manual loading command
vim.api.nvim_create_user_command("GoDapLoad", function()
    M.load()
    vim.notify("Go DAP loaded for current buffer")
end, {
    desc = "Load Go debugger for current buffer",
})

return M

