local pack = require("config.pack")

if not pack.add({
	{ src = pack.gh("nvim-treesitter/nvim-treesitter"), version = "main" },
}) then
	return
end

local treesitter = require("nvim-treesitter")

local desired_parsers = {
	"bash",
	"c",
	"c_sharp",
	"diff",
	"go",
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

treesitter.install(parsers)

local function start(buf, language)
	if not vim.treesitter.language.add(language) then
		return
	end

	vim.treesitter.start(buf, language)

	if vim.treesitter.query.get(language, "indents") then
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

		local installed = treesitter.get_installed("parsers")
		if vim.tbl_contains(installed, language) then
			start(args.buf, language)
		elseif vim.tbl_contains(available, language) then
			treesitter.install(language):await(function()
				start(args.buf, language)
			end)
		else
			start(args.buf, language)
		end
	end,
})
