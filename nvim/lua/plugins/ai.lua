-- disabled
do return end
local pack = require("config.pack")

if not pack.add({
	pack.gh("zbirenbaum/copilot.lua"),
}) then
	return
end

require("copilot").setup({
	panel = { enabled = false },
	suggestion = {
		enabled = true,
		auto_trigger = true,
		hide_during_completion = true,
		debounce = 30,
		trigger_on_accept = true,
		keymap = {
			accept = "<C-e>",
			accept_word = false,
			accept_line = false,
			next = "<M-]>",
			prev = "<M-[>",
			dismiss = "<C-]>",
		},
	},
	nes = { enabled = false },
	should_attach = function(bufnr)
		return vim.bo[bufnr].buflisted and vim.bo[bufnr].buftype == ""
	end,
	copilot_node_command = "node",
	server = { type = "nodejs" },
})
