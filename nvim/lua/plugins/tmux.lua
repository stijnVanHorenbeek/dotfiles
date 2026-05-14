local pack = require("config.pack")

if not pack.add({
	pack.gh("christoomey/vim-tmux-navigator"),
}) then
	return
end

vim.keymap.set("n", "<C-h>", "<cmd><C-U>TmuxNavigateLeft<CR>", { desc = "Tmux/window left" })
vim.keymap.set("n", "<C-j>", "<cmd><C-U>TmuxNavigateDown<CR>", { desc = "Tmux/window down" })
vim.keymap.set("n", "<C-k>", "<cmd><C-U>TmuxNavigateUp<CR>", { desc = "Tmux/window up" })
vim.keymap.set("n", "<C-l>", "<cmd><C-U>TmuxNavigateRight<CR>", { desc = "Tmux/window right" })
vim.keymap.set("n", "<C-\\>", "<cmd><C-U>TmuxNavigatePrevious<CR>", { desc = "Tmux/window previous" })
