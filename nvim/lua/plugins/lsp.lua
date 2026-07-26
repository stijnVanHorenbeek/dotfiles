local pack = require("config.pack")

if not pack.add({
		pack.gh("neovim/nvim-lspconfig"),
		pack.gh("mason-org/mason.nvim"),
		pack.gh("mason-org/mason-lspconfig.nvim"),
		pack.gh("WhoIsSethDaniel/mason-tool-installer.nvim"),
		pack.gh("folke/lazydev.nvim"),
		pack.gh("b0o/schemastore.nvim"),
		pack.gh("seblyng/roslyn.nvim"),
	})
then
	return
end

-- Preprocess LSP hover floats before treesitter/render-markdown parse them.
-- Roslyn emits &nbsp; HTML entities and backslash-escaped punctuation
-- optimised for VS Code's HTML renderer; neither renders correctly in Neovim.
vim.api.nvim_create_autocmd("FileType", {
	pattern = "markdown",
	group = vim.api.nvim_create_augroup("stijn-lsp-hover-preprocess", { clear = true }),
	callback = function(args)
		local buf = args.buf
		vim.schedule(function()
			if not vim.api.nvim_buf_is_valid(buf) then
				return
			end
			-- only touch floating windows
			local is_float = false
			for _, win in ipairs(vim.fn.win_findbuf(buf)) do
				if vim.api.nvim_win_get_config(win).relative ~= "" then
					is_float = true
					break
				end
			end
			if not is_float then
				return
			end
			local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
			local changed = false
			for i, line in ipairs(lines) do
				local new = line
					:gsub("&nbsp;", "\xc2\xa0")
					:gsub("\\([%^%~%(%)%[%]%{%}%<%>%.%!%#%|%*%_%+%-])", "%1")
				if new ~= line then
					lines[i] = new
					changed = true
				end
			end
			if changed then
				local was_modifiable = vim.bo[buf].modifiable
				vim.bo[buf].modifiable = true
				vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
				vim.bo[buf].modifiable = was_modifiable
			end
		end)
	end,
})

require("lazydev").setup({
	library = {
		{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
	},
})

vim.filetype.add({
	extension = {
		kql = "kusto",
		csl = "kusto",
	},
})

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
	group = vim.api.nvim_create_augroup("stijn-filetypes", { clear = true }),
	pattern = { "*.yaml", "*.yml", "*.tpl" },
	callback = function(args)
		local path = vim.api.nvim_buf_get_name(args.buf)
		local dir = vim.fs.dirname(path)
		if not dir then
			return
		end

		local chart = vim.fs.find("Chart.yaml", { path = dir, upward = true, type = "file" })[1]
		if chart and path:match("/templates/") then
			vim.bo[args.buf].filetype = "helm"
		end
	end,
})

local capabilities = require("blink.cmp").get_lsp_capabilities()
local odin_command = vim.fn.exepath("odin")

vim.lsp.config("*", { capabilities = capabilities })

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("stijn-lsp-attach", { clear = true }),
	callback = function(event)
		local map = function(keys, func, desc, mode)
			vim.keymap.set(mode or "n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
		end

		local snacks = require("snacks")
		map("grn", vim.lsp.buf.rename, "Rename")
		map("gra", vim.lsp.buf.code_action, "Code action", { "n", "x" })
		map("grD", vim.lsp.buf.declaration, "Goto declaration")
		map("grd", snacks.picker.lsp_definitions, "Goto definition")
		map("gri", snacks.picker.lsp_implementations, "Goto implementation")
		map("grr", snacks.picker.lsp_references, "Goto references")
		map("grt", snacks.picker.lsp_type_definitions, "Goto type definition")
		map("gO", snacks.picker.lsp_symbols, "Document symbols")
		map("gW", snacks.picker.lsp_workspace_symbols, "Workspace symbols")
		map("K", function()
			vim.lsp.buf.hover({
				border = "rounded",
				max_width = math.max(80, vim.o.columns - 4),
				max_height = 24,
			})
		end, "Hover documentation")

		local client = vim.lsp.get_client_by_id(event.data.client_id)
		if client and client:supports_method("textDocument/documentHighlight", event.buf) then
			local group = vim.api.nvim_create_augroup("stijn-lsp-highlight", { clear = false })
			vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
				buffer = event.buf,
				group = group,
				callback = vim.lsp.buf.document_highlight,
			})
			vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
				buffer = event.buf,
				group = group,
				callback = vim.lsp.buf.clear_references,
			})
			vim.api.nvim_create_autocmd("LspDetach", {
				buffer = event.buf,
				group = group,
				once = true,
				callback = function(detach_event)
					vim.lsp.buf.clear_references()
					vim.api.nvim_clear_autocmds({ group = group, buffer = detach_event.buf })
				end,
			})
		end

		if client and client:supports_method("textDocument/inlayHint", event.buf) then
			map("<leader>th", function()
				vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
			end, "Toggle inlay hints")
		end
	end,
})

require("mason").setup({
	registries = {
		"github:mason-org/mason-registry",
		"github:Crashdummyy/mason-registry",
	},
})

require("mason-lspconfig").setup({ automatic_enable = false })

require("mason-tool-installer").setup({
	ensure_installed = {
		"lua-language-server",
		"gopls",
		"typescript-language-server",
		"rust-analyzer",
		"clangd",
		"helm-ls",
		"yaml-language-server",
		"roslyn",
		"stylua",
		"biome",
		"csharpier",
		"basedpyright",
		"ruff",
		"ocaml-lsp",
		"ocamlformat",
		"ols",
	},
})

vim.lsp.config("lua_ls", {
	on_init = function(client)
		client.server_capabilities.documentFormattingProvider = false

		if client.workspace_folders then
			local path = client.workspace_folders[1].name
			if
				path ~= vim.fn.stdpath("config")
				and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
			then
				return
			end
		end

		client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua or {}, {
			runtime = { version = "LuaJIT", path = { "lua/?.lua", "lua/?/init.lua" } },
			workspace = {
				checkThirdParty = false,
				library = vim.api.nvim_get_runtime_file("", true),
			},
		})
	end,
	settings = {
		Lua = {
			format = { enable = false },
			completion = { callSnippet = "Replace" },
		},
	},
})

vim.lsp.config("gopls", {
	settings = {
		gopls = {
			gofumpt = true,
			completeUnimported = true,
			usePlaceholders = true,
			staticcheck = true,
		},
	},
})

vim.lsp.config("basedpyright", {
	settings = {
		basedpyright = {
			analysis = {
				typeCheckingMode = "standard",
			},
		},
	},
})
vim.lsp.config("ts_ls", {})
vim.lsp.config("rust_analyzer", {})
vim.lsp.config("ols", {
	filetypes = { "odin" },
	root_markers = { "ols.json", ".git" },
	init_options = odin_command ~= "" and {
		odin_command = odin_command,
	} or nil,
})
-- NOTE: OCaml tools need the active opam switch environment. Mason's bare
-- ocamllsp can start outside opam and fail to find dune/project packages.
vim.lsp.config("ocamllsp", {
	cmd = { "opam", "exec", "--", "ocamllsp" },
})
vim.lsp.config("clangd", {
	cmd = {
		"clangd",
		"--background-index",
		"--clang-tidy",
		"--header-insertion=iwyu",
		"--completion-style=detailed",
	},
})
vim.lsp.config("helm_ls", {
	filetypes = { "helm" },
	root_markers = { "Chart.yaml" },
	single_file_support = false,
})

local yaml_schemas = require("schemastore").yaml.schemas()
yaml_schemas["https://raw.githubusercontent.com/microsoft/azure-pipelines-vscode/master/service-schema.json"] = {
	"azure-pipelines.yml",
	"azure-pipelines.yaml",
	"azure-pipelines-*.yml",
	"azure-pipelines-*.yaml",
	"*-ci.yml",
	"*-ci.yaml",
	"*-ci-*.yml",
	"*-ci-*.yaml",
	"*-cd.yml",
	"*-cd.yaml",
	"*-cd-*.yml",
	"*-cd-*.yaml",
	"*-pr-ci.yml",
	"*-pr-ci.yaml",
	"*-release.yml",
	"*-release.yaml",
	"*-template.yml",
	"*-template.yaml",
	"**/_templates/**/*.yml",
	"**/_templates/**/*.yaml",
	"**/azdo-templates/*-example.yml",
	"**/azdo-templates/*-example.yaml",
	"**/azdo-templates/templates/**/*.yml",
	"**/azdo-templates/templates/**/*.yaml",
	".azuredevops/**/*.yml",
	".azuredevops/**/*.yaml",
	"pipelines/**/*.yml",
	"pipelines/**/*.yaml",
}

vim.lsp.config("yamlls", {
	settings = {
		yaml = {
			validate = true,
			completion = true,
			hover = true,
			schemaStore = { enable = false, url = "" },
			schemas = yaml_schemas,
		},
	},
})

vim.lsp.config("kusto_ls", {
	cmd = {
		"node",
		"/Users/stijn/repositories/personal/vscode-ext-kusto/out/server/server.js",
		"--stdio",
	},
	filetypes = { "kusto" },
	root_markers = { ".git" },
	single_file_support = true,
})

vim.lsp.config("roslyn", {
	capabilities = capabilities,
	settings = {
		-- limit analysis to open files only; full solution analysis hammers CPU
		-- and causes nvim to hang on quit waiting for roslyn to finish
		["csharp|background_analysis"] = {
			dotnet_analyzer_diagnostics_scope = "openFiles",
			dotnet_compiler_diagnostics_scope = "openFiles",
		},
	},
})
require("roslyn").setup({
	-- razor extension auto-detected from mason but this roslyn version does not
	-- support its --razorSourceGenerator / --razorDesignTimePath args → crashes on start
	extensions = { razor = { enabled = false } },
	filewatching = "roslyn",
})

vim.lsp.enable({
	"lua_ls",
	"gopls",
	"basedpyright",
	"ts_ls",
	"rust_analyzer",
	"ols",
	"ocamllsp",
	"clangd",
	"helm_ls",
	"yamlls",
	"kusto_ls",
	"roslyn",
})
