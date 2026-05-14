vim.loader.enable()

vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.have_nerd_font = true

require("config.options")
require("config.diagnostics")
require("config.keymaps")
require("config.autocmds")
require("config.pack")
require("plugins")
