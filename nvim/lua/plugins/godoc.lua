local pack = require("config.pack")

local godoc = { src = pack.gh("fredrikaverpil/godoc.nvim") }
if vim.version and vim.version.range then
	godoc.version = vim.version.range("*")
end

if not pack.add({ godoc }) then
	return
end

require("godoc").setup({
	adapters = {
		{
			name = "go",
			opts = {
				command = "GoDoc",
				get_syntax_info = function()
					return {
						filetype = "godoc",
						language = "godoc",
					}
				end,
			},
		},
	},
	picker = { type = "snacks" },
})

vim.keymap.set("n", "<leader>sG", "<cmd>GoDoc<CR>", { desc = "[S]earch [G]o docs" })
