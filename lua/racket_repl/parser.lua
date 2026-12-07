local M = {}

function M.parse(output)
	-- Handle both passing and failing test summaries.
	local total = output:match("Ran (%d+) tests?%.")
	local failed = output:match("(%d+) of the %d+ tests? failed%.")

	-- Successful tests use a different output format.
	if not total then
		total = output:match("All (%d+) tests? passed!")
	end

	total = tonumber(total)
	failed = tonumber(failed) or 0

	if not total then
		return nil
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
		passed = total - failed,
		failed = failed,
		failures = failures,
	}
end

return M
