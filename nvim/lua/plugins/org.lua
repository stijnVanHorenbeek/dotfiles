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

vim.keymap.set("n", "<leader>oa", function()
	require("orgmode").action("agenda.prompt")
end, { desc = "[O]rg [A]genda" })
vim.keymap.set("n", "<leader>oc", function()
	require("orgmode").action("capture.prompt")
end, { desc = "[O]rg [C]apture" })
