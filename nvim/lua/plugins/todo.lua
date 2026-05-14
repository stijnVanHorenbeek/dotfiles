local pack = require("config.pack")

if not pack.add({
	pack.gh("nvim-lua/plenary.nvim"),
	pack.gh("folke/todo-comments.nvim"),
}) then
	return
end

require("todo-comments").setup({})

local Snacks = require("snacks")

local function pick_todos(opts)
	if not Snacks.picker.todo_comments then
		vim.notify("Todo picker not ready", vim.log.levels.WARN)
		return
	end
	Snacks.picker.todo_comments(opts)
end

vim.keymap.set("n", "]t", function()
	require("todo-comments").jump_next()
end, { desc = "Next todo comment" })

vim.keymap.set("n", "[t", function()
	require("todo-comments").jump_prev()
end, { desc = "Previous todo comment" })

vim.keymap.set("n", "<leader>st", function()
	pick_todos()
end, { desc = "[S]earch [T]odos" })

vim.keymap.set("n", "<leader>sT", function()
	pick_todos({ keywords = { "TODO", "FIX", "FIXME" } })
end, { desc = "[S]earch [T]odos/Fixes" })
