local pack = require("config.pack")

if not pack.add({
	pack.gh("nvim-lua/plenary.nvim"),
	pack.gh("folke/todo-comments.nvim"),
}) then
	return
end

require("todo-comments").setup({})

vim.keymap.set("n", "]t", function()
	require("todo-comments").jump_next()
end, { desc = "Next todo comment" })

vim.keymap.set("n", "[t", function()
	require("todo-comments").jump_prev()
end, { desc = "Previous todo comment" })

vim.keymap.set("n", "<leader>st", "<cmd>TodoQuickFix<CR>", { desc = "[S]earch [T]odos" })
