local M = {}

function M.gh(repo)
	return "https://github.com/" .. repo
end

function M.add(specs)
	if not vim.pack then
		if not vim.g.stijn_vim_pack_missing_notified and #vim.api.nvim_list_uis() > 0 then
			vim.g.stijn_vim_pack_missing_notified = true
			vim.notify("vim.pack requires Neovim 0.12+", vim.log.levels.WARN)
		end
		return false
	end

	vim.pack.add(specs, { confirm = false })
	return true
end

function M.run_build(name, cmd, cwd)
	local result = vim.system(cmd, { cwd = cwd }):wait()
	if result.code ~= 0 then
		local output = result.stderr ~= "" and result.stderr or result.stdout
		vim.notify(("Build failed for %s:\n%s"):format(name, output), vim.log.levels.ERROR)
	end
end

return M
