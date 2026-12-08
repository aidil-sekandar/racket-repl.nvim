local M = {}

function M.run(filepath, config, callback)
	if vim.fn.executable("racket") ~= 1 then
		vim.notify("racket-repl: Racket executable not found", vim.log.levels.ERROR)
		return
	end

	local plugin_root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":h:h:h")

	local wrapper = plugin_root .. "/racket/memory-runner.rkt"
	local limit = config.memory_limit_mb or 256

	if vim.fn.filereadable(wrapper) ~= 1 then
		vim.notify("racket-repl: memory runner not found", vim.log.levels.ERROR)
		return
	end

	vim.system({
		"racket",
		wrapper,
		tostring(limit),
		filepath,
	}, { text = true }, function(result)
		vim.schedule(function()
			local stdout = result.stdout or ""
			local stderr = result.stderr or ""
			local memory_exceeded = result.code == 125
				and stderr:find("RACKET_REPL_MEMORY_LIMIT_EXCEEDED", 1, true) ~= nil

			if memory_exceeded then
				stderr = string.format("Racket execution stopped: memory limit exceeded (%d MiB).", limit)

				-- Ensure the error is not duplicated across output streams.
				stdout = ""
			end

			callback({
				stdout = stdout,
				stderr = stderr,
				code = result.code,
				memory_exceeded = memory_exceeded,
			})
		end)
	end)
end

return M
