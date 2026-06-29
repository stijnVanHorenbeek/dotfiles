local pack = require("config.pack")

local molten_python = vim.fn.expand("~/.virtualenvs/molten/bin/python")
if vim.fn.executable(molten_python) == 1 and not vim.g.python3_host_prog then
	vim.g.python3_host_prog = molten_python
end

if not pack.add({
	pack.gh("benlubas/molten-nvim"),
}) then
	return
end

vim.g.molten_auto_open_output = false
vim.g.molten_wrap_output = true
vim.g.molten_virt_text_output = true
vim.g.molten_virt_text_max_lines = 12
vim.g.molten_output_win_max_height = 20
vim.g.molten_output_win_max_width = 120
vim.g.molten_image_provider = "none"

local function run_percent_cell()
	local current_line = vim.api.nvim_win_get_cursor(0)[1]
	local line_count = vim.api.nvim_buf_line_count(0)

	local start_line = current_line
	local found_separator = false
	while start_line >= 1 do
		local line = vim.api.nvim_buf_get_lines(0, start_line - 1, start_line, false)[1]
		if line:match("^# %%%%") then
			found_separator = true
			break
		end
		start_line = start_line - 1
	end

	if not found_separator then
		vim.notify("No # %% cell marker found above cursor", vim.log.levels.INFO)
		return
	end

	local separator = vim.api.nvim_buf_get_lines(0, start_line - 1, start_line, false)[1] or ""
	if separator:match("%[markdown%]") or separator:match("%[md%]") then
		vim.notify("Current cell is markdown; not sending to kernel", vim.log.levels.INFO)
		return
	end

	local end_line = line_count
	for line_number = start_line + 1, line_count do
		local line = vim.api.nvim_buf_get_lines(0, line_number - 1, line_number, false)[1]
		if line:match("^# %%%%") then
			end_line = line_number - 1
			break
		end
	end

	local first_code_line = start_line + 1
	if first_code_line > end_line then
		vim.notify("Current cell is empty", vim.log.levels.INFO)
		return
	end

	local last_line_text = vim.api.nvim_buf_get_lines(0, end_line - 1, end_line, false)[1] or ""
	vim.fn.setpos("'<", { 0, first_code_line, 1, 0 })
	vim.fn.setpos("'>", { 0, end_line, math.max(#last_line_text, 1), 0 })
	vim.cmd("MoltenEvaluateVisual")
end

vim.keymap.set("n", "<localleader>mi", ":MoltenInit<CR>", { silent = true, desc = "Molten init kernel" })
vim.keymap.set("n", "<localleader>ri", ":MoltenInfo<CR>", { silent = true, desc = "Molten info" })
vim.keymap.set("n", "<localleader>rc", run_percent_cell, { silent = true, desc = "Molten run current # %% cell" })
vim.keymap.set("n", "<localleader>rl", ":MoltenEvaluateLine<CR>", { silent = true, desc = "Molten run line" })
vim.keymap.set("n", "<localleader>rr", ":MoltenReevaluateCell<CR>", { silent = true, desc = "Molten re-run cell" })
vim.keymap.set("n", "<localleader>ro", ":noautocmd MoltenEnterOutput<CR>", { silent = true, desc = "Molten open output" })
vim.keymap.set("n", "<localleader>rh", ":MoltenHideOutput<CR>", { silent = true, desc = "Molten hide output" })
vim.keymap.set("n", "<localleader>rd", ":MoltenDelete<CR>", { silent = true, desc = "Molten delete output" })
vim.keymap.set("n", "<localleader>rD", ":MoltenDelete!<CR>", { silent = true, desc = "Molten delete all outputs" })
vim.keymap.set("n", "<localleader>rs", ":MoltenRestart<CR>", { silent = true, desc = "Molten restart kernel" })
vim.keymap.set("v", "<localleader>r", ":<C-u>MoltenEvaluateVisual<CR>gv", { silent = true, desc = "Molten run selection" })
