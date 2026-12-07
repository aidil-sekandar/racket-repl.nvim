local M = {}

local defaults = {
	console = {
		height = 15,
	},
	tests = {
		auto_open = "on_failure",
		position = "right",
	},
}

M.config = vim.deepcopy(defaults)

function M.setup(opts)
	M.config = vim.tbl_deep_extend("force", vim.deepcopy(defaults), opts or {})
end

function M.run()
	vim.notify("RacketRun: not implemented yet")
end

function M.toggle_console()
	vim.notify("RacketConsole: not implemented yet")
end

function M.toggle_tests()
	vim.notify("RacketTests: not implemented yet")
end

return M
