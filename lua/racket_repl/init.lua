local runner = require("racket_repl.runner")
local parser = require("racket_repl.parser")
local tests = require("racket_repl.tests")
local console = require("racket_repl.console")
local errors = require("racket_repl.errors")

local M = {}

local defaults = {
	console = {
		height = 15,
	},
	tests = {
		auto_open = "on_failure",
		position = "right",
	},
	errors = {
		height = 10,
	},
}

M.config = vim.deepcopy(defaults)

function M.setup(opts)
	M.config = vim.tbl_deep_extend("force", vim.deepcopy(defaults), opts or {})

	console.setup(M.config.console)
	errors.setup(M.config.errors)
end

function M.run()
	local buf = vim.api.nvim_get_current_buf()
	local filepath = vim.api.nvim_buf_get_name(buf)

	-- Ensure the current file is a Racket file.
	if vim.fn.fnamemodify(filepath, ":e") ~= "rkt" then
		vim.notify("racket-repl: current file is not a .rkt file", vim.log.levels.WARN)
		return
	end

	-- Require the file to be saved before execution.
	if vim.bo[buf].modified then
		vim.notify("racket-repl: save the file before running", vim.log.levels.WARN)
		return
	end

	-- Execute Racket asynchronously.
	runner.run(filepath, function(result)
		-- Parse HtDP test results.
		local summary = parser.parse(result.stdout .. "\n" .. result.stderr)

		if result.code ~= 0 then
			local output = result.stderr

			if output == "" then
				output = result.stdout
			end

			if output ~= "" then
				errors.show(output, filepath)
			else
				errors.close()
			end
		else
			errors.close()
		end

		if summary then
			tests.render(summary, filepath)

			local auto_open = M.config.tests.auto_open

			if auto_open == "always" or (auto_open == "on_failure" and summary.failed > 0) then
				tests.open()
			end
		end

		-- Detect runtime errors and failed tests.
		local has_failure = result.code ~= 0 or (summary ~= nil and summary.failed > 0)

		local message

		-- Display a short test summary when tests are detected.
		if summary then
			message =
				string.format("Tests: %d total, %d passed, %d failed", summary.total, summary.passed, summary.failed)

		-- Normal execution without tests.
		elseif result.code == 0 then
			message = "Program finished."

		-- Runtime error.
		else
			message = "Program exited with an error."
		end

		vim.notify(message, has_failure and vim.log.levels.WARN or vim.log.levels.INFO, { title = "Racket" })
	end)
end

function M.toggle_console()
	console.toggle()
end

function M.toggle_tests()
	tests.toggle()
end

return M
