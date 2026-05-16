local pack = require("config.pack")

if not pack.add({ pack.gh("lukas-reineke/indent-blankline.nvim") }) then
	return
end

require("ibl").setup({})
