local M = {}

local hooks_installed = false

local function install_hooks()
	if hooks_installed or not vim.pack then
		return
	end
	hooks_installed = true

	vim.api.nvim_create_autocmd("PackChanged", {
		group = vim.api.nvim_create_augroup("stijn-pack-hooks", { clear = true }),
		callback = function(ev)
			local name = ev.data.spec.name
			local kind = ev.data.kind
			if kind ~= "install" and kind ~= "update" then
				return
			end

			if name == "LuaSnip" and vim.fn.has("win32") ~= 1 and vim.fn.executable("make") == 1 then
				M.run_build(name, { "make", "install_jsregexp" }, ev.data.path)
			end

			if name == "nvim-treesitter" then
				if not ev.data.active then
					vim.cmd.packadd("nvim-treesitter")
				end
				vim.cmd("TSUpdate")
			end

			if name == "molten-nvim" then
				local python_host = vim.fn.expand("~/.virtualenvs/molten/bin/python")
				if vim.fn.executable("uv") == 1 then
					M.run_build(name, {
						"sh",
						"-c",
						"uv venv ~/.virtualenvs/molten --python=3.13 --allow-existing && uv pip install pynvim jupyter_client nbformat --python=$HOME/.virtualenvs/molten/bin/python",
					}, ev.data.path)
				elseif vim.fn.executable("python3") == 1 then
					M.run_build(name, {
						"sh",
						"-c",
						"mkdir -p ~/.virtualenvs && python3 -m venv ~/.virtualenvs/molten && ~/.virtualenvs/molten/bin/python -m pip install pynvim jupyter_client nbformat",
					}, ev.data.path)
				end

				if vim.fn.executable(python_host) == 1 then
					vim.g.python3_host_prog = python_host
				end
				vim.schedule(function()
					if vim.fn.exists(":UpdateRemotePlugins") == 2 then
						vim.cmd("UpdateRemotePlugins")
					else
						vim.notify("Install molten remote plugin with :UpdateRemotePlugins", vim.log.levels.WARN)
					end
				end)
			end

			if name == "godoc.nvim" and vim.fn.executable("go") == 1 then
				M.run_build(name, { "go", "install", "github.com/lotusirous/gostdsym/stdsym@latest" }, ev.data.path)
			end
		end,
	})
end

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

	install_hooks()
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
