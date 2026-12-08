-- init.lua
-- This is the entry point of the configuration.
-- Most of the configuration is done via runtimepath loading of lua files.
--

-- Set leader and localleader
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- expect a nerd font to be installed
vim.g.have_nerd_font = true

-- Disable netrw (using oil.nvim / neo-tree instead)
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Clipboard over OSC 52: the forwarded $TMUX points at the host tmux socket,
-- which does not exist in the container. Terminals mostly refuse OSC 52 reads,
-- so paste returns the unnamed register; paste from the host with Cmd-V.
local osc52 = require("vim.ui.clipboard.osc52")
local function paste()
	return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") }
end
vim.g.clipboard = {
	name = "OSC 52",
	copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
	paste = { ["+"] = paste, ["*"] = paste },
}
vim.opt.clipboard = "unnamedplus"

-- Plugins are managed by the built-in vim.pack (see `:help vim.pack`).
-- The lockfile nvim-pack-lock.json lives next to this file, but the config is
-- mounted read-only in the container, so vim.pack can't write it there. Add
-- and update plugins on the host and commit the lockfile:
--   NVIM_APPNAME=fiege-claude/config/nvim nvim +"lua vim.pack.update()"
vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local data = ev.data
		if data.spec.name == "telescope-fzf-native.nvim" and data.kind ~= "delete" then
			vim.system({ "make" }, { cwd = data.path })
		end
	end,
})

-- clocker forwards git into the workspace container when the cwd is under
-- /workspace; cloning from the data dir keeps it in this container.
local cwd = vim.uv.cwd()
vim.fn.mkdir(vim.fn.stdpath("data"), "p")
vim.uv.chdir(vim.fn.stdpath("data"))
local ok, err = pcall(vim.pack.add, {
	{ src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
	"https://github.com/folke/snacks.nvim",
	"https://github.com/nvim-tree/nvim-web-devicons",
	"https://github.com/nvim-lua/plenary.nvim",
	"https://github.com/nvim-telescope/telescope.nvim",
	"https://github.com/nvim-telescope/telescope-fzf-native.nvim",
	"https://github.com/nvim-telescope/telescope-ui-select.nvim",
	"https://github.com/nvim-telescope/telescope-symbols.nvim",
	{ src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") },
	"https://github.com/moyiz/blink-emoji.nvim",
	"https://github.com/lewis6991/gitsigns.nvim",
	"https://github.com/echasnovski/mini.nvim",
	"https://github.com/tpope/vim-sleuth",
	"https://github.com/MeanderingProgrammer/render-markdown.nvim",
	"https://github.com/nvim-lualine/lualine.nvim",
	"https://github.com/stevearc/oil.nvim",
}, { confirm = false })
vim.uv.chdir(cwd)
if not ok then
	vim.notify("vim.pack.add failed:\n" .. tostring(err), vim.log.levels.ERROR)
end

require("rv.plugins")
