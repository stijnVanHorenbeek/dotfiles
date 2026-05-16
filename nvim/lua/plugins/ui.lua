local pack = require("config.pack")

if not pack.add({
		pack.gh("folke/which-key.nvim"),
		pack.gh("nvim-mini/mini.nvim"),
		pack.gh("NMAC427/guess-indent.nvim"),
	})
then
	return
end

require("which-key").setup({
	delay = 300,
	icons = { mappings = vim.g.have_nerd_font },
	spec = {
		{ "<leader>s", group = "[S]earch", mode = { "n", "v" } },
		{ "<leader>c", group = "[C]onflict" },
		{ "<leader>g", group = "[G]it" },
		{ "<leader>o", group = "[O]rg" },
		{ "<leader>oi", group = "[O]rg [I]nsert/date" },
		{ "<leader>ol", group = "[O]rg [L]inks" },
		{ "<leader>on", group = "[O]rg [N]otes" },
		{ "<leader>t", group = "[T]oggle" },
	},
})

require("mini.ai").setup({
	mappings = {
		around_next = "aa",
		inside_next = "ii",
	},
	n_lines = 500,
})

require("mini.surround").setup()

local statusline = require("mini.statusline")
statusline.setup({ use_icons = vim.g.have_nerd_font })
statusline.section_location = function()
	return "%2l:%-2v"
end

require("guess-indent").setup({})
