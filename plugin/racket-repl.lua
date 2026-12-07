if vim.g.loaded_racket_repl then
	return
end

vim.g.loaded_racket_repl = true

local repl = require("racket_repl")

vim.api.nvim_create_user_command("RacketRun", function()
	repl.run()
end, {
	desc = "Run the current Racket file",
})

vim.api.nvim_create_user_command("RacketConsole", function()
	repl.toggle_console()
end, {
	desc = "Toggle the Racket console",
})

vim.api.nvim_create_user_command("RacketTests", function()
	repl.toggle_tests()
end, {
	desc = "Toggle Racket test results",
})
