-- Themes:
vim.pack.add({
	"https://github.com/tpope/vim-dadbod",
	"https://github.com/kristijanhusak/vim-dadbod-ui",
	"https://github.com/folke/todo-comments.nvim",
	"https://github.com/NicolasGB/jj.nvim",
	"https://github.com/stevearc/oil.nvim",
	"https://github.com/julienvincent/hunk.nvim",
	"https://github.com/MunifTanjim/nui.nvim", -- Required for hunk.nvim
	"https://github.com/sindrets/diffview.nvim",
})

local todo = require("todo-comments")
todo.setup({
	signs = false,
	gui_style = {
		fg = "NONE",
		bg = "NONE",
	},
	highlight = {
		multiline = false,
		keyword = "fg",
		after = "",
	}
})

-- oil
require("oil").setup({
	columns = {
		"icon",
		"permission",
		"size",
		"mtime",
	},
	keymaps = {
		["<C-p>"] = false,
		["<C-s>"] = false,
	}
})

vim.cmd("colorscheme minima")
-- Plenary: Required by Telescope
vim.pack.add({ { src = "https://github.com/nvim-lua/plenary.nvim" } })
-- Telescope
require("calderty.plugins.telescope")
-- Git
require('jj').setup({
	diff = {
		backend = "diffview",
	},
})
require("calderty.plugins.git")

-- Debugger
require("calderty.plugins.debugger")

require("hunk").setup({
	ui = {
		tree = {
			-- Mode can be `nested`, `flat`, or `compact`
			mode = "compact",
			-- Width of the tree (or float). 0 < n <= 1 = fraction of editor width, n > 1 = columns
			width = .125,
			-- When true the file tree opens as a floating window instead of a fixed split
		},
	}
})

require("diffview").setup({})
