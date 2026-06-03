-- disabled
do return end
local pack = require("config.pack")

if not pack.add({
		"https://github.com/nvim-treesitter/nvim-treesitter",
		"https://github.com/nvim-mini/mini.nvim",
		"https://github.com/MeanderingProgrammer/render-markdown.nvim",
	})
then
	return
end

require("render-markdown").setup({
	completions = { lsp = { enabled = true } },
	render_modes = { "n", "c", "t" },
	anti_conceal = { enabled = false },
	injections = {
		gitcommit = {
			enabled = true,
			query = [[
                ((message) @injection.content
                    (#set! injection.combined)
                    (#set! injection.include-children)
                    (#set! injection.language "markdown"))
            ]],
		},
	},
})
