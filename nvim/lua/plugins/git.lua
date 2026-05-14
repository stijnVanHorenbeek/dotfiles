local pack = require("config.pack")

if
	not pack.add({
		pack.gh("nvim-lua/plenary.nvim"),
		pack.gh("lewis6991/gitsigns.nvim"),
		pack.gh("tpope/vim-fugitive"),
		pack.gh("sindrets/diffview.nvim"),
		pack.gh("akinsho/git-conflict.nvim"),
	})
then
	return
end

require("diffview").setup({
	enhanced_diff_hl = true,
})

require("git-conflict").setup({
	default_mappings = {
		ours = "<leader>co",
		theirs = "<leader>ct",
		both = "<leader>ca",
		none = "dx",
		next = "]x",
		prev = "[x",
	},
	default_commands = true,
	disable_diagnostics = false,
})

require("gitsigns").setup({
	signs = {
		add = { text = "+" },
		change = { text = "~" },
		delete = { text = "_" },
		topdelete = { text = "‾" },
		changedelete = { text = "~" },
	},
	on_attach = function(bufnr)
		local gs = package.loaded.gitsigns
		local map = function(mode, lhs, rhs, desc)
			vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
		end

		map("n", "]c", function()
			if vim.wo.diff then
				vim.cmd.normal({ "]c", bang = true })
			else
				gs.next_hunk()
			end
		end, "Next git hunk")

		map("n", "[c", function()
			if vim.wo.diff then
				vim.cmd.normal({ "[c", bang = true })
			else
				gs.prev_hunk()
			end
		end, "Previous git hunk")

		map("n", "<leader>gs", gs.stage_hunk, "[G]it [S]tage hunk")
		map("n", "<leader>gr", gs.reset_hunk, "[G]it [R]eset hunk")
		map("v", "<leader>gs", function()
			gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
		end, "[G]it [S]tage hunk")
		map("v", "<leader>gr", function()
			gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
		end, "[G]it [R]eset hunk")
		map("n", "<leader>gS", gs.stage_buffer, "[G]it [S]tage buffer")
		map("n", "<leader>gu", gs.undo_stage_hunk, "[G]it [U]ndo stage hunk")
		map("n", "<leader>gR", gs.reset_buffer, "[G]it [R]eset buffer")
		map("n", "<leader>gp", gs.preview_hunk, "[G]it [P]review hunk")
		map("n", "<leader>gb", function()
			gs.blame_line({ full = true })
		end, "[G]it [B]lame line")
		map("n", "<leader>gd", gs.diffthis, "[G]it [D]iff this")
	end,
})

vim.keymap.set("n", "<leader>gg", "<cmd>Git<CR>", { desc = "[G]it status" })
vim.keymap.set("n", "<leader>gv", "<cmd>DiffviewOpen<CR>", { desc = "[G]it diff [V]iew" })
vim.keymap.set("n", "<leader>gq", "<cmd>DiffviewClose<CR>", { desc = "[G]it diff close" })
vim.keymap.set("n", "<leader>gh", "<cmd>DiffviewFileHistory %<CR>", { desc = "[G]it file [H]istory" })
vim.keymap.set("n", "<leader>gH", "<cmd>DiffviewFileHistory<CR>", { desc = "[G]it repo [H]istory" })
