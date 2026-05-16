local pack = require("config.pack")

if not pack.add({ pack.gh("windwp/nvim-autopairs") }) then
	return
end

require("nvim-autopairs").setup({})
