local M = {}

function M.run(filepath, callback)
	if vim.fn.executable("racket") ~= 1 then
		vim.notify("racket-repl: Racket executable not found", vim.log.levels.ERROR)
		return
	end

	vim.system({
		"racket",
		"-e",
		"(require test-engine/racket-tests)",
		"-t",
		filepath,
		"-e",
		"(test)",
	}, { text = true }, function(result)
		vim.schedule(function()
			callback({
				stdout = result.stdout or "",
				stderr = result.stderr or "",
				code = result.code,
			})
		end)
	end)
end

return M
