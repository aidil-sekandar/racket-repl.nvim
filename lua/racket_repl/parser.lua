local M = {}

function M.parse(output)
	-- Recognize Racket's test summary formats.
	local total = output:match("Ran (%d+) tests?%.")
	local passed = output:match("(%d+) tests? passed%.")
	local failed = output:match("(%d+) of the %d+ tests? failed%.")

	-- Some successful runs use a different summary.
	if not total then
		total = output:match("All (%d+) tests? passed!")
	end

	total = tonumber(total)
	passed = tonumber(passed)
	failed = tonumber(failed)

	if not total then
		return nil
	end

	-- Calculate the missing count using the available summary.
	if passed then
		failed = total - passed
	elseif failed then
		passed = total - failed
	else
		-- A recognized summary without counts is not enough
		-- to determine whether tests passed or failed.
		if output:match("All %d+ tests? passed!") then
			passed = total
			failed = 0
		else
			return nil
		end
	end

	local failures = {}

	-- Match each failure and its source location.
	local pattern = "Actual value%s+│%s*(.-)%s*│%s+differs from%s+│%s*(.-)%s*│"
		.. ".-in ([^\n]+), line (%d+), column (%d+)"

	for actual, expected, file, line, column in output:gmatch(pattern) do
		table.insert(failures, {
			actual = vim.trim(actual),
			expected = vim.trim(expected),
			file = file,
			line = tonumber(line),
			column = tonumber(column),
		})
	end

	return {
		total = total,
		passed = passed,
		failed = failed,
		failures = failures,
	}
end

return M
