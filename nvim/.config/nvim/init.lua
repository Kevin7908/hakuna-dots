-- Entry point: Neovim runs this file on startup.
-- Each require("config.x") loads lua/config/x.lua.

-- The leader key must be set before any keymap that uses it
vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.options")
require("config.keymaps")
require("config.autocmds")
