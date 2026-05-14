local pack = require("config.pack")

if not pack.add({
	pack.gh("nvim-orgmode/orgmode"),
}) then
	return
end

require("orgmode").setup({
	org_agenda_files = {
		"~/orgfiles/refile.org",
		"~/orgfiles/projects.org",
		"~/orgfiles/journal.org",
		"~/orgfiles/someday.org",
	},
	org_default_notes_file = "~/orgfiles/refile.org",
	org_todo_keywords = { "TODO", "IN_PROGRESS", "WAITING", "|", "DONE", "CANCELLED" },
	org_agenda_span = "day",
	org_capture_templates = {
		t = {
			description = "Task (Inbox)",
			template = "** TODO %?\n   %U\n   %a",
			target = "~/orgfiles/refile.org",
			headline = "Inbox",
		},
	},
})

local function org_action(action)
	return function()
		require("orgmode").action(action)
	end
end

vim.keymap.set("n", "<leader>oa", org_action("agenda.prompt"), { desc = "[O]rg [A]genda" })
vim.keymap.set("n", "<leader>oc", org_action("capture.prompt"), { desc = "[O]rg [C]apture" })

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("stijn-org-aliases", { clear = true }),
	pattern = "org",
	callback = function(args)
		local opts = function(desc)
			return { buffer = args.buf, desc = desc }
		end

		vim.keymap.set("n", "<leader>ot", org_action("org_mappings.todo_next_state"), opts("[O]rg [T]odo next state"))
		vim.keymap.set(
			"n",
			"<leader>oT",
			org_action("org_mappings.todo_prev_state"),
			opts("[O]rg [T]odo previous state")
		)
		vim.keymap.set("n", "<leader>os", org_action("org_mappings.org_schedule"), opts("[O]rg [S]chedule"))
		vim.keymap.set("n", "<leader>od", org_action("org_mappings.org_deadline"), opts("[O]rg [D]eadline"))
		vim.keymap.set("n", "<leader>op", org_action("org_mappings.outline_up_heading"), opts("[O]rg goto [P]arent"))
	end,
})
