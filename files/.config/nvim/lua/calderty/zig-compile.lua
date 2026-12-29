-- integrate zig build --watch into compiler
M = {}
---@class State
---@field cmd string[] The command to be run
---@field status number Current Status of build
---@field running boolean Is the compiler running

State = {
	cmd = { "bash", "-c", "zig", "build", "--watch", "-fincremental", "--error-style", "minimal_clear", "2>&1", ">/dev/null", "|", "errpt", vim.v.servername },
	status = -1,
	running = false,
}

local status_codes = {
	ok = "[OK]",
	fail = "[FAIL]",
	err = "[ERR]",
	run = "[RUN]",
	unk = "[UNK]"
}

---@param out vim.SystemCompleted
local compileExitHandler = function(out)
	State.running = false
	error("Compile Process terminated: " .. out.signal .. "(".. out.code .. ")");
end

M.compile = function()
	State.running = true
	vim.system(State.cmd, {
		stdout = false,
		stderr = false,
		timeout = nil,
	}, compileExitHandler)
end

M.status = function()
	local status = ""
	if State.status == 0 then
		status = "%#DiagnosticInfo#" .. status_codes.ok .. "%*"
	elseif State.status == -1 then
		status = "%#DiagnosticInfo#" .. status_codes.unk .. "%*"
	elseif State.status == 2 then
		status = "%#DiagnosticError#" .. status_codes.err .. "%*"
	else
		status = "%#DiagnosticWarn#" .. status_codes.fail .. "%*"
	end
	return status
end

-- local group = vim.api.nvim_create_augroup('calderty.zig-compile', { clear = true })
-- vim.api.nvim_create_autocmd("BufEnter", {
-- 	group=group,
-- 	pattern="*.zig",
-- 	callback=function(ev)
-- 		if State.running == false then
-- 			M.compile()
-- 		end
-- end
-- })


M.setCommand = function()
	vim.ui.input({ prompt = "New Command: " }, function(input) State.cmd = vim.fn.split(input) end)
end
vim.api.nvim_create_user_command("Zccmd", M.setCommand, { desc = "Change command for Zig Compile" })

return M
