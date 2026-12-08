local M = {}

local console = require("racket_repl.console")
local ns = vim.api.nvim_create_namespace("racket_repl_errors")

M.buf = nil
M.win = nil
M.source_file = nil
M.location = nil
M.height = 10

local function ensure_buffer()
	if M.buf and vim.api.nvim_buf_is_valid(M.buf) then
		return
	end

	M.buf = vim.api.nvim_create_buf(false, true)

	vim.bo[M.buf].buftype = "nofile"
	vim.bo[M.buf].bufhidden = "hide"
	vim.bo[M.buf].swapfile = false
	vim.bo[M.buf].modifiable = false

	vim.api.nvim_buf_set_name(M.buf, "Racket Errors")

	vim.keymap.set("n", "<CR>", function()
		M.jump_to_error()
	end, {
		buffer = M.buf,
		silent = true,
		desc = "Jump to Racket error",
	})

	vim.keymap.set("n", "q", function()
		M.close()
	end, {
		buffer = M.buf,
		silent = true,
		desc = "Close Racket errors",
	})
end

function M.setup(config)
	config = config or {}
	M.height = config.height or 10
end

function M.open()
	ensure_buffer()

	if M.win and vim.api.nvim_win_is_valid(M.win) then
		return
	end

	local previous_win = vim.api.nvim_get_current_win()
	local console_win = console.get_window()

	if console_win then
		vim.api.nvim_set_current_win(console_win)
		vim.cmd("rightbelow vsplit")
	else
		vim.cmd("botright " .. M.height .. "split")
	end

	M.win = vim.api.nvim_get_current_win()
	vim.api.nvim_win_set_buf(M.win, M.buf)

	vim.wo[M.win].number = false
	vim.wo[M.win].relativenumber = false
	vim.wo[M.win].signcolumn = "no"
	vim.wo[M.win].wrap = false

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

function M.show(message, filepath)
	if not message or message == "" then
		return
	end

	ensure_buffer()

	M.source_file = filepath
	M.location = nil

	local raw_lines = vim.split(message:gsub("\r\n", "\n"), "\n", { plain = true })

	-- Remove the trailing empty line, if present.
	if raw_lines[#raw_lines] == "" then
		table.remove(raw_lines)
	end

	-- Extract the source location from the first error line.
	local first_line = raw_lines[1] or ""
	local filename, line, column, description = first_line:match("^(.-):(%d+):(%d+):%s*(.*)$")

	local lines = {
		"Racket Errors",
		string.rep("─", 35),
		"",
	}

	local heading_line = #lines + 1

	if filename then
		M.location = {
			line = tonumber(line),
			column = tonumber(column),
		}

		table.insert(lines, string.format("✗ %s:%s:%s", filename, line, column))

		table.insert(lines, "  " .. description)
	else
		table.insert(lines, "✗ Execution Error")
		table.insert(lines, "  " .. first_line)
	end

	-- Preserve the remaining Racket error output.
	for i = 2, #raw_lines do
		table.insert(lines, "  " .. raw_lines[i])
	end

	vim.bo[M.buf].modifiable = true
	vim.api.nvim_buf_set_lines(M.buf, 0, -1, false, lines)
	vim.bo[M.buf].modifiable = false

	vim.api.nvim_buf_clear_namespace(M.buf, ns, 0, -1)

	for index, text in ipairs(lines) do
		local group = nil

		if text == "Racket Errors" then
			group = "Title"
		elseif text:match("^✗") then
			group = "DiagnosticError"
		end

		if group then
			vim.api.nvim_buf_set_extmark(M.buf, ns, index - 1, 0, {
				end_col = #text,
				hl_group = group,
				priority = 100,
			})
		end
	end

	-- Store the heading line for navigation.
	M.heading_line = heading_line

	M.open()
end

function M.jump_to_error()
	if not M.location or not M.source_file then
		return
	end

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

	vim.api.nvim_win_set_cursor(0, {
		M.location.line,
		math.max(0, M.location.column - 1),
	})
end

return M
