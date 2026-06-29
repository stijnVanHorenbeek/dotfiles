local pack = require("config.pack")

if not pack.add({
	pack.gh("folke/snacks.nvim"),
}) then
	return
end

require("snacks").setup({
	picker = { enabled = true },
	input = { enabled = true },
	image = {
		doc = {
			enabled = true,
			inline = true,
			float = true,
		},
	},
	notifier = {
		enabled = true,
		top_down = false,
	},
	quickfile = { enabled = true },
})

local Snacks = require("snacks")
local map = vim.keymap.set

map("n", "<leader>sh", function()
	Snacks.picker.help()
end, { desc = "[S]earch [H]elp" })
map("n", "<leader>sk", function()
	Snacks.picker.keymaps()
end, { desc = "[S]earch [K]eymaps" })
map("n", "<leader>sf", function()
	Snacks.picker.files()
end, { desc = "[S]earch [F]iles" })
map("n", "<leader>sg", function()
	Snacks.picker.grep()
end, { desc = "[S]earch by [G]rep" })
map({ "n", "v" }, "<leader>sw", function()
	Snacks.picker.grep_word()
end, { desc = "[S]earch current [W]ord" })
map("n", "<leader>sd", function()
	Snacks.picker.diagnostics()
end, { desc = "[S]earch [D]iagnostics" })
map("n", "<leader>sr", function()
	Snacks.picker.resume()
end, { desc = "[S]earch [R]esume" })
map("n", "<leader>s.", function()
	Snacks.picker.recent()
end, { desc = "[S]earch recent files" })
map("n", "<leader>sc", function()
	Snacks.picker.commands()
end, { desc = "[S]earch [C]ommands" })
map("n", "<leader><leader>", function()
	Snacks.picker.buffers()
end, { desc = "Find buffers" })
map("n", "<leader>/", function()
	Snacks.picker.lines()
end, { desc = "Search buffer lines" })
map("n", "<leader>sn", function()
	Snacks.picker.files({ cwd = vim.fn.stdpath("config") })
end, { desc = "[S]earch [N]eovim files" })
