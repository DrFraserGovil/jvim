local M = {}

-- Show the current buffer in window <target_winnr>, and step this window back to the previous buffer
function M.move_buffer(target_winnr)
  local current_win = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_get_current_buf()
  local target_win = vim.fn.win_getid(target_winnr)
  if target_win == 0 then return end -- invalid window number
  vim.api.nvim_set_current_win(target_win)
  vim.cmd("buffer " .. buf)
  vim.api.nvim_set_current_win(current_win)
  vim.cmd("bprevious")
end

-- Jump to the LSP definition of the symbol under the cursor, but show it in window <winnr>
-- (the request is made from the current window; all results go to the quickfix list)
function M.definition_in(winnr)
	local target = vim.fn.win_getid(winnr)
	if target == 0 then return vim.notify("No window " .. winnr, vim.log.levels.WARN) end
	vim.lsp.buf.definition({
		on_list = function(t)
			vim.fn.setqflist({}, " ", t)
			vim.api.nvim_set_current_win(target)
			vim.cmd("cfirst")
			vim.cmd("normal! zz")
		end,
	})
end

return M
