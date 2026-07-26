local pack = require("config.pack")

local home = vim.env.HOME
local work_repo = vim.fs.normalize(home .. "/repositories/work")
local work_dotnet = home .. "/.work/dotnet"
local dotnet_root = "/opt/homebrew/opt/dotnet/libexec"

local function is_work_file(filename)
	local path = vim.fs.normalize(filename)
	return vim.startswith(path, work_repo .. "/")
end

local function csharpier_cwd(_, ctx)
	if not is_work_file(ctx.filename) then
		return nil
	end

	return vim.fs.root(ctx.filename, { ".git", ".editorconfig" }) or vim.fs.dirname(ctx.filename)
end

local function csharpier_env()
	vim.fn.mkdir(work_dotnet .. "/home", "p")
	vim.fn.mkdir(work_dotnet .. "/nuget/packages", "p")
	vim.fn.mkdir(work_dotnet .. "/nuget/http-cache", "p")
	vim.fn.mkdir(work_dotnet .. "/nuget/temp", "p")
	vim.fn.mkdir(work_dotnet .. "/nuget/plugins-cache", "p")
	vim.fn.mkdir(work_dotnet .. "/nuget/credprovider-tokens", "p")
	vim.fn.mkdir(work_dotnet .. "/nuget/msal", "p")
	vim.fn.mkdir(work_dotnet .. "/log", "p")

	return {
		HOME = work_dotnet .. "/home",
		DOTNET_ROOT = dotnet_root,
		DOTNET_ROOT_ARM64 = dotnet_root,
		DOTNET_CLI_HOME = work_dotnet .. "/home",
		NUGET_PACKAGES = work_dotnet .. "/nuget/packages",
		NUGET_HTTP_CACHE_PATH = work_dotnet .. "/nuget/http-cache",
		NUGET_TEMP = work_dotnet .. "/nuget/temp",
		NUGET_SCRATCH = work_dotnet .. "/nuget/temp",
		NUGET_PLUGINS_CACHE_PATH = work_dotnet .. "/nuget/plugins-cache",
		NUGET_CREDENTIALPROVIDER_SESSIONTOKENCACHE_PATH = work_dotnet .. "/nuget/credprovider-tokens",
		ARTIFACTS_CREDENTIALPROVIDER_MSAL_FILECACHE_ENABLED = "false",
		ARTIFACTS_CREDENTIALPROVIDER_MSAL_FILECACHE_LOCATION = work_dotnet .. "/nuget/msal/msal.cache",
		ARTIFACTS_CREDENTIALPROVIDER_MSAL_ALLOW_BROKER = "false",
		ARTIFACTS_CREDENTIALPROVIDER_LOG_PATH = work_dotnet .. "/log/credential-provider.log",
		DOTNET_NOLOGO = "1",
		DOTNET_CLI_TELEMETRY_OPTOUT = "1",
		DOTNET_SKIP_FIRST_TIME_EXPERIENCE = "1",
		DOTNET_CLI_WORKLOAD_UPDATE_NOTIFY_DISABLE = "1",
	}
end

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
	formatters = {
		csharpier = {
			command = "csharpier",
			args = { "format" },
			cwd = csharpier_cwd,
			require_cwd = true,
			condition = function(_, ctx)
				return is_work_file(ctx.filename)
			end,
			env = csharpier_env,
		},
		ocamlformat = {
			command = "opam",
			args = { "exec", "--", "ocamlformat", "--enable-outside-detected-project", "--name", "$FILENAME", "-" },
		},
		["format-dune-file"] = {
			command = "opam",
			args = { "exec", "--", "dune", "format-dune-file" },
			stdin = true,
		},
	},
	formatters_by_ft = {
		lua = { "stylua" },
		cs = { "csharpier" },
		python = { "ruff_format" },
		ocaml = { "ocamlformat" },
		dune = { "format-dune-file" },
		odin = { "odinfmt" },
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
		hcl = { "hcl" },
	},
})

vim.keymap.set({ "n", "v" }, "<leader>f", function()
	require("conform").format({ async = true })
end, { desc = "[F]ormat buffer" })

require("conform").formatters.ruff_format = vim.tbl_extend("force", require("conform.formatters.ruff_format"), {
	args = { "format", "--line-length", "999", "--stdin-filename", "$FILENAME", "-" },
})
