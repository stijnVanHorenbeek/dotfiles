local pack = require("config.pack")

if
	not pack.add({
		pack.gh("neovim/nvim-lspconfig"),
		pack.gh("mason-org/mason.nvim"),
		pack.gh("mason-org/mason-lspconfig.nvim"),
		pack.gh("WhoIsSethDaniel/mason-tool-installer.nvim"),
		pack.gh("j-hui/fidget.nvim"),
		pack.gh("folke/lazydev.nvim"),
		pack.gh("b0o/schemastore.nvim"),
		pack.gh("seblyng/roslyn.nvim"),
	})
then
	return
end

require("fidget").setup({})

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

local capabilities = require("blink.cmp").get_lsp_capabilities()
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

vim.lsp.config("ts_ls", {})
vim.lsp.config("rust_analyzer", {})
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
vim.lsp.config("yamlls", {
	settings = {
		yaml = {
			validate = true,
			completion = true,
			hover = true,
			schemaStore = { enable = false, url = "" },
			schemas = require("schemastore").yaml.schemas(),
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

vim.lsp.config("roslyn", { capabilities = capabilities })
require("roslyn").setup({
	extensions = {
		razor = { enabled = false },
	},
})

vim.lsp.enable({
	"lua_ls",
	"gopls",
	"ts_ls",
	"rust_analyzer",
	"clangd",
	"helm_ls",
	"yamlls",
	"kusto_ls",
	"roslyn",
})
