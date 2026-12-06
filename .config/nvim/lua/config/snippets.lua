local M = {}

M.go = {
	iferr = [[
if err != nil {
    ${1:return err}
}
$0
]],

	errw = [[
if err != nil {
    return fmt.Errorf("${1:operation failed}: %w", err)
}
$0
]],

	errors = [[
var Err${1:NotFound} = errors.New("${2:resource not found}")
$0
]],

	test = [[
func Test${1:FunctionName}(t *testing.T) {
    tests := []struct {
        name string
        want ${2:string}
    }{
        {
            name: "${3:default}",
            want: ${4:""},
        },
    }

    for _, tt := range tests {
        t.Run(tt.name, func(t *testing.T) {
            ${5:// test implementation}
        })
    }
}
$0
]],
}

function M.expand(trigger)
	local snippet = M.go[trigger]
	if snippet then
		vim.snippet.expand(snippet)
	end
end

function M.setup()
	vim.keymap.set("i", "<C-k>", function()
		vim.snippet.jump(1)
	end, { desc = "Next snippet placeholder" })

	vim.keymap.set("s", "<C-k>", function()
		vim.snippet.jump(1)
	end)

	vim.keymap.set({ "i", "s" }, "<C-j>", function()
		vim.snippet.jump(-1)
	end, { desc = "Previous snippet placeholder" })
	vim.keymap.set("i", "<C-e>", function()
		local line = vim.api.nvim_get_current_line()
		local col = vim.fn.col(".") - 1
		local before_cursor = line:sub(1, col)

		local trigger = before_cursor:match("(%S+)$")
		if not trigger or not M.go[trigger] then
			return
		end

		local start_col = col - #trigger

		vim.api.nvim_buf_set_text(
			0,
			vim.api.nvim_win_get_cursor(0)[1] - 1,
			start_col,
			vim.api.nvim_win_get_cursor(0)[1] - 1,
			col,
			{}
		)

		vim.snippet.expand(M.go[trigger])
	end, { desc = "Expand Go snippet" })
end

return M
