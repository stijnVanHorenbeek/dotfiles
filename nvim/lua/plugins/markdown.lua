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
	-- lsp completions off: the fake LSP server fires LspAttach and pollutes blink
	completions = { lsp = { enabled = false } },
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
