local runner = require("racket_repl.runner")
local parser = require("racket_repl.parser")
local tests = require("racket_repl.tests")
local console = require("racket_repl.console")
local errors = require("racket_repl.errors")

local M = {}

-- Default plugin configuration.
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
	execution = {
		memory_limit_mb = 256,
	},
}

M.config = vim.deepcopy(defaults)

function M.setup(opts)
	M.config = vim.tbl_deep_extend("force", vim.deepcopy(defaults), opts or {})

	-- Validate memory limit.
	local limit = M.config.execution.memory_limit_mb

	if type(limit) ~= "number" or limit <= 0 or limit % 1 ~= 0 then
		error("racket-repl: execution.memory_limit_mb must be a positive integer")
	end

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

	-- Execute Racket asynchronously with memory configuration.
	runner.run(filepath, M.config.execution, function(result)
		local stdout = result.stdout or ""
		local stderr = result.stderr or ""

		-- Parse HtDP test results.
		local summary = parser.parse(stdout .. "\n" .. stderr)

		-- Detect execution failures.
		local memory_exceeded = result.memory_exceeded == true
		local runtime_error = result.code ~= 0
		local tests_failed = summary ~= nil and summary.failed > 0

		local has_failure = memory_exceeded or runtime_error or tests_failed

		-- Display runtime errors.
		if runtime_error or memory_exceeded then
			local output = stderr ~= "" and stderr or stdout

			if memory_exceeded then
				local memory_message = string.format(
					"Racket execution stopped: memory limit exceeded (%d MiB).",
					M.config.execution.memory_limit_mb
				)

				if output ~= "" then
					output = memory_message .. "\n\n" .. output
				else
					output = memory_message
				end
			end

			if output ~= "" then
				errors.show(output, filepath)
			else
				errors.close()
			end
		else
			errors.close()
		end

		-- Update test results.
		if summary then
			tests.render(summary, filepath)

			local auto_open = M.config.tests.auto_open

			if auto_open == "always" or (auto_open == "on_failure" and summary.failed > 0) then
				tests.open()
			end
		end

		-- Build execution notification.
		local message

		if runtime_error or memory_exceeded then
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

		-- Ensure the notification message is a valid string.
		message = tostring(message or "Program finished.")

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
