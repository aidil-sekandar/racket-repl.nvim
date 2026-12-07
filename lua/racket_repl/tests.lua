local M = {}

local console = require("racket_repl.console")
local ns = vim.api.nvim_create_namespace("racket_repl_tests")

M.buf = nil
M.win = nil
M.source_file = nil
M.locations = {}

-- Create the scratch buffer only when needed.
local function ensure_buffer()
	if M.buf and vim.api.nvim_buf_is_valid(M.buf) then
		return
	end

	M.buf = vim.api.nvim_create_buf(false, true)

	vim.bo[M.buf].buftype = "nofile"
	vim.bo[M.buf].bufhidden = "hide"
	vim.bo[M.buf].swapfile = false

	vim.api.nvim_buf_set_name(M.buf, "Racket Tests")

	-- Buffer-local keybindings.
	vim.keymap.set("n", "<CR>", function()
		M.jump_to_failure()
	end, {
		buffer = M.buf,
		silent = true,
		desc = "Jump to Racket test failure",
	})

	vim.keymap.set("n", "q", function()
		M.close()
	end, {
		buffer = M.buf,
		silent = true,
		desc = "Close Racket test results",
	})
end

function M.open()
	ensure_buffer()

	-- Avoid opening duplicate windows.
	if M.win and vim.api.nvim_win_is_valid(M.win) then
		return
	end

	-- open console window
	local previous_win = vim.api.nvim_get_current_win()
	local console_win = console.get_window()

	if console_win then
		-- Split the console window vertically.
		vim.api.nvim_set_current_win(console_win)
		vim.cmd("rightbelow vsplit")
	else
		-- No console: use a bottom horizontal split.
		vim.cmd("botright 10split")
	end

	M.win = vim.api.nvim_get_current_win()

	vim.api.nvim_win_set_buf(M.win, M.buf)

	vim.wo[M.win].number = false
	vim.wo[M.win].relativenumber = false
	vim.wo[M.win].signcolumn = "no"
	vim.wo[M.win].wrap = false

	-- Return focus to the previous window.
	if vim.api.nvim_win_is_valid(previous_win) then
		vim.api.nvim_set_current_win(previous_win)
	end
end

function M.close()
	if M.win and vim.api.nvim_win_is_valid(M.win) then
		vim.api.nvim_win_close(M.win, true)
	end

	M.win = nil
end

function M.toggle()
	if M.win and vim.api.nvim_win_is_valid(M.win) then
		M.close()
	else
		M.open()
	end
end

function M.render(summary, filepath)
	if not summary then
		return
	end

	ensure_buffer()

	M.source_file = filepath
	M.locations = {}

	local lines = {
		"Racket Tests",
		string.rep("─", 35),
		string.format("Ran %d tests: %d passed, %d failed", summary.total, summary.passed, summary.failed),
		"",
	}

	-- Render individual failures.
	for _, failure in ipairs(summary.failures) do
		local heading_line = #lines + 1

		table.insert(lines, string.format("✗ %s:%d", failure.file, failure.line))

		M.locations[heading_line] = {
			line = failure.line,
			column = failure.column,
		}

		table.insert(lines, "  Expected: " .. failure.expected)

		table.insert(lines, "  Actual:   " .. failure.actual)

		table.insert(lines, "")
	end

	if summary.failed == 0 then
		table.insert(lines, "✓ All tests passed!")
	end

	-- Update the scratch buffer.
	vim.bo[M.buf].modifiable = true

	vim.api.nvim_buf_set_lines(M.buf, 0, -1, false, lines)

	vim.bo[M.buf].modifiable = false

	-- Remove highlights from previous runs.
	vim.api.nvim_buf_clear_namespace(M.buf, ns, 0, -1)

	-- Apply theme-aware highlighting.
	for index, line in ipairs(lines) do
		local group = nil

		if line:match("^✗") then
			group = "DiagnosticError"
		elseif line:match("^✓") then
			group = "DiagnosticOk"
		elseif line:match("^Ran %d+ tests") then
			group = summary.failed > 0 and "DiagnosticWarn" or "DiagnosticOk"
		elseif line == "Racket Tests" then
			group = "Title"
		end

		if group then
			vim.api.nvim_buf_set_extmark(M.buf, ns, index - 1, 0, {
				end_col = #line,
				hl_group = group,
				priority = 100,
			})
		end
	end
end

function M.jump_to_failure()
	if not M.win or not vim.api.nvim_win_is_valid(M.win) then
		return
	end

	local cursor = vim.api.nvim_win_get_cursor(M.win)
	local location = M.locations[cursor[1]]

	if not location or not M.source_file then
		return
	end

	-- Find the source editor.
	local source_win = nil

	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		local buf = vim.api.nvim_win_get_buf(win)

		if vim.api.nvim_buf_get_name(buf) == M.source_file then
			source_win = win
			break
		end
	end

	if source_win then
		vim.api.nvim_set_current_win(source_win)
	else
		vim.cmd("aboveleft split")
		vim.cmd.edit(vim.fn.fnameescape(M.source_file))
	end

	vim.api.nvim_win_set_cursor(0, { location.line, location.column })
end

return M
