local Terminal = require("toggleterm.terminal").Terminal

local M = {}

local repl = nil

function M.setup(config)
	repl = Terminal:new({
		count = 99,
		cmd = "racket",
		direction = "horizontal",
		size = config.height or 15,
		hidden = true,
		close_on_exit = false,
		auto_scroll = true,
		on_open = function(term)
			vim.cmd("startinsert")
		end,
	})
end

function M.toggle()
	if not repl then
		vim.notify("racket-repl: console is not initialized", vim.log.levels.ERROR)
		return
	end

	repl:toggle()
end

function M.get_window()
	if not repl then
		return nil
	end

	local win = repl.window

	if win and vim.api.nvim_win_is_valid(win) then
		return win
	end

	return nil
end

return M
