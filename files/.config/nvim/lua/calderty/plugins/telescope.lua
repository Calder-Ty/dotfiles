vim.pack.add({
	{ src = "https://github.com/nvim-telescope/telescope.nvim" },
	{ src = "https://github.com/nvim-telescope/telescope-ui-select.nvim" },
})

require("telescope").setup({
	extension = {
		["ui-select"] = {
			require("telescope.themes").get_dropdown {}
		}
	}
})

require("telescope").load_extension('ui-select')
local builtin = require("telescope.builtin")
local finders = require("telescope.finders")
local pickers = require("telescope.pickers")
local sorters = require("telescope.sorters")
local conf = require("telescope.config").values

-- Customization
local M = {}

-- We cache the results of "git rev-parse"
-- Process creation is expensive in Windows, so this reduces latency
local is_inside_work_tree = {}

M.project_files = function(opts)
	local cwd = vim.fn.getcwd()
	if is_inside_work_tree[cwd] == nil then
		vim.fn.system("git rev-parse --is-inside-work-tree")
		is_inside_work_tree[cwd] = vim.v.shell_error == 0
	end

	if is_inside_work_tree[cwd] then
		require("telescope.builtin").git_files(opts)
	else
		require("telescope.builtin").find_files(opts)
	end
end

M.search_tasks_finder = finders.new_dynamic({
	entry_maker = function(line)
		local entry = vim.fn.split(line, "adoc:")
		if (entry[1] == nil) then return end
		local file = entry[1] .. "adoc"
		return {
			value = file,
			ordinal = entry[2],
			display = line,
			path = file,
		}
	end,

	fn = function(prompt)
		if (not prompt) then
			return { "search for task..." }
		end
		local search = string.gsub(prompt, ' ', '|')
		local job = vim.system(
			{"rg", "--color=never", "-c", search, "tasks/"},
			{},
			nil
		)
		local result = job:wait(1000)
		return vim.fn.split(result.stdout, "\n", true)
	end,
})

--- @function
M.search_tasks = function(opts)
	pickers.new(
		opts,
		{
			prompt_title = "Issue Search",
			finder = M.search_tasks_finder,
			sorter = sorters.file_sorter,
			previewer = conf.file_previewer(opts),
		}):find()
end

-- set keymaps
vim.keymap.set("n", "<leader>pf", function() M.project_files({ no_ignore = false, hidden = true }) end, {})
vim.keymap.set("n", "<leader><C-r>", builtin.registers, {})
vim.keymap.set("n", "<leader>tt", function() M.search_tasks({}) end, {})
vim.keymap.set("n", "<C-p>", function() M.project_files({ hidden = true }) end, {})
vim.keymap.set("n", "<leader>a", builtin.live_grep, {})
vim.keymap.set("n", "<A-f>", builtin.lsp_document_symbols, {})
vim.keymap.set("n", "<leader>ps", builtin.grep_string, {})
vim.keymap.set("n", "<leader><leader>d", builtin.diagnostics, {})
vim.keymap.set("n", "<F1>", builtin.help_tags, {})
vim.keymap.set("n", "<F11>", builtin.keymaps, {})
vim.keymap.set("n", "z=", builtin.spell_suggest, {})
vim.keymap.set("n", "<leader>vq", builtin.quickfix, { desc = "View Quickfixlist" })
