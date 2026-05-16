local pack = require("config.pack")

if not pack.add({
	pack.gh("stevearc/oil.nvim"),
}) then
	return
end

require("oil").setup({
	default_file_explorer = true,
	columns = {},
	delete_to_trash = true,
	skip_confirm_for_simple_edits = true,
	lsp_file_methods = {
		enabled = true,
		timeout_ms = 1000,
		autosave_changes = "unmodified",
	},
	view_options = {
		show_hidden = true,
	},
	keymaps = {
		["q"] = "actions.close",
		["<C-v>"] = "actions.select_vsplit",
		["<C-s>"] = "actions.select_split",
		["<C-t>"] = "actions.select_tab",
		["<C-p>"] = "actions.preview",
		["<C-r>"] = "actions.refresh",
		["-"] = "actions.parent",
		["_"] = "actions.open_cwd",
	},
})

vim.keymap.set("n", "-", "<cmd>Oil<CR>", { desc = "Open parent directory" })
vim.keymap.set("n", "<leader>e", function()
	vim.notify("NO FILE TREE, YOU COWARD!", vim.log.levels.WARN)
end, { desc = "Do not open file tree" })
