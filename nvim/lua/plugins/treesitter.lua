local pack = require("config.pack")

if not pack.add({
	{ src = pack.gh("nvim-treesitter/nvim-treesitter"), version = "main" },
}) then
	return
end

local treesitter = require("nvim-treesitter")

treesitter.setup({
	install_dir = vim.fs.joinpath(vim.fn.stdpath("data"), "site"),
})

local godoc_parser = {
	install_info = {
		url = "https://github.com/fredrikaverpil/tree-sitter-godoc",
		revision = "d12a20fe9f9b4e9c604937d3e66193c33587b4fd",
		queries = "queries",
	},
	filetype = "godoc",
	tier = 2,
}

local function register_godoc_parser()
	require("nvim-treesitter.parsers").godoc = godoc_parser
	vim.treesitter.language.register("godoc", "godoc")
end

register_godoc_parser()

vim.api.nvim_create_autocmd("User", {
	pattern = "TSUpdate",
	group = vim.api.nvim_create_augroup("stijn-treesitter-godoc", { clear = true }),
	callback = register_godoc_parser,
})

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
	pattern = "*.godoc",
	group = vim.api.nvim_create_augroup("stijn-godoc-filetype", { clear = true }),
	callback = function()
		vim.bo.filetype = "godoc"
	end,
})

local desired_parsers = {
	"bash",
	"c",
	"c_sharp",
	"diff",
	"go",
	"godoc",
	"gomod",
	"helm",
	"html",
	"javascript",
	"json",
	"kusto",
	"lua",
	"luadoc",
	"markdown",
	"markdown_inline",
	"query",
	"rust",
	"tsx",
	"typescript",
	"vim",
	"vimdoc",
	"yaml",
}

local available = treesitter.get_available()
local parsers = vim.tbl_filter(function(parser)
	return vim.tbl_contains(available, parser)
end, desired_parsers)

local installed_parsers = treesitter.get_installed("parsers")
local installed_queries = treesitter.get_installed("queries")

local missing_parsers = vim.tbl_filter(function(parser)
	return not vim.tbl_contains(installed_parsers, parser)
end, parsers)

local missing_queries = vim.tbl_filter(function(parser)
	return vim.tbl_contains(installed_parsers, parser) and not vim.tbl_contains(installed_queries, parser)
end, parsers)

treesitter.install(missing_parsers)
treesitter.install(missing_queries, { force = true })

local function start(buf, language)
	if not vim.api.nvim_buf_is_valid(buf) or not vim.treesitter.language.add(language) then
		return
	end

	vim.treesitter.start(buf, language)

	if vim.api.nvim_buf_is_valid(buf) and vim.treesitter.query.get(language, "indents") then
		vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
	end
end

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("stijn-treesitter", { clear = true }),
	callback = function(args)
		local language = vim.treesitter.language.get_lang(args.match)
		if not language then
			return
		end

		local parser_installed = vim.tbl_contains(treesitter.get_installed("parsers"), language)
		local query_installed = vim.tbl_contains(treesitter.get_installed("queries"), language)

		if parser_installed and query_installed then
			start(args.buf, language)
		elseif vim.tbl_contains(available, language) then
			local bufnr = args.buf
			treesitter.install(language, { force = parser_installed and not query_installed }):await(function()
				start(bufnr, language)
			end)
		else
			start(args.buf, language)
		end
	end,
})
