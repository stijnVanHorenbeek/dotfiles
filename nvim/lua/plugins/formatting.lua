local pack = require("config.pack")

if not pack.add({
	pack.gh("stevearc/conform.nvim"),
}) then
	return
end

require("conform").setup({
	notify_on_error = false,
	default_format_opts = {
		lsp_format = "fallback",
	},
	formatters_by_ft = {
		lua = { "stylua" },
		cs = { "csharpier" },
		python = { "ruff_format" },
		xml = { "xmllint" },
		go = { "gofumpt", "goimports", stop_after_first = false },
		javascript = { "biome" },
		typescript = { "biome" },
		javascriptreact = { "biome" },
		typescriptreact = { "biome" },
		json = { "biome" },
		jsonc = { "biome" },
		json5 = { "prettier" },
		jsonl = { "jq" },
		yaml = { "yq" },
	},
})

vim.keymap.set({ "n", "v" }, "<leader>f", function()
	require("conform").format({ async = true })
end, { desc = "[F]ormat buffer" })

require("conform").formatters.ruff_format = vim.tbl_extend("force", require("conform.formatters.ruff_format"), {
	args = { "format", "--line-length", "999", "--stdin-filename", "$FILENAME", "-" },
})
