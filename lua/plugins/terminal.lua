return {
	'akinsho/toggleterm.nvim',
	version = "*",
	config = function()
		require("toggleterm").setup({
			open_mapping = [[<C-S-t>]],
			direction='vertical',
			shell = "fish",
			name="Terminal",
			size = vim.o.columns * 0.4,	
			shade_terminals = false,
			highlights = {
				Normal = {
				  guibg = "#2C001E", -- your custom dark background
			  }
		  },
		})
		vim.keymap.set("t", "<M-e>", "<M-e>", { desc = "Edit current fish command in editor" })
		vim.opt.guicursor = "n-v-c:block,i-ci-ve:ver25,r-cr:hor20,o:hor50,t:ver25-TermCursor"
		local function sync_term_cursor(col_offset)
		  local win = vim.api.nvim_get_current_win()
		  local norm_pos = vim.api.nvim_win_get_cursor(win) -- { row (1-based), byte_col (0-based) }
		  local norm_row, norm_byte_col = norm_pos[1], norm_pos[2]

		  -- Convert byte offset to character count so prompt icons/UTF-8 symbols don't skew the count
		  local line = vim.api.nvim_buf_get_lines(0, norm_row - 1, norm_row, false)[1] or ""
		  local target_char_col = vim.fn.strchars(line:sub(1, norm_byte_col)) + col_offset

		  vim.cmd("startinsert")

		  vim.schedule(function()
			if vim.fn.mode() ~= "t" then return end
			local term_pos = vim.api.nvim_win_get_cursor(win)
			local term_row, term_byte_col = term_pos[1], term_pos[2]

			if norm_row == term_row then
			  local term_line = vim.api.nvim_buf_get_lines(0, term_row - 1, term_row, false)[1] or ""
			  local term_char_col = vim.fn.strchars(term_line:sub(1, term_byte_col))
			  local diff = target_char_col - term_char_col

			  if diff ~= 0 then
				local key = diff > 0 and "<Right>" or "<Left>"
				local seq = vim.api.nvim_replace_termcodes(
				  string.rep(key, math.abs(diff)),
				  true,
				  false,
				  true
				)
				vim.api.nvim_feedkeys(seq, "n", false)
			  end
			end
		  end)
		end
local function send_to_term(keys, stay_in_insert)
  local win = vim.api.nvim_get_current_win()
  local norm_row = vim.api.nvim_win_get_cursor(win)[1]

  vim.cmd("startinsert")

  vim.schedule(function()
    if vim.fn.mode() ~= "t" then return end
    local term_row = vim.api.nvim_win_get_cursor(win)[1]

    if norm_row == term_row then
      local seq = vim.api.nvim_replace_termcodes(keys, true, false, true)
      vim.api.nvim_feedkeys(seq, "n", false)
    end

    if not stay_in_insert then
      vim.defer_fn(function()
        if vim.fn.mode() == "t" then
          local exit_term = vim.api.nvim_replace_termcodes("<C-\\><C-n>", true, false, true)
          vim.api.nvim_feedkeys(exit_term, "n", false)
        end
      end, 20)
    end
  end)
end		vim.api.nvim_create_autocmd("TermOpen", {
		  callback = function(ev)
			vim.keymap.set("n", "i", function()
			  sync_term_cursor(0)
			end, { buffer = ev.buf, desc = "Enter Terminal mode at Normal cursor" })

			vim.keymap.set("n", "a", function()
			  sync_term_cursor(1)
			end, { buffer = ev.buf, desc = "Enter Terminal mode after Normal cursor" })
-- dd: clear entire fish command line and return to Normal mode
    vim.keymap.set("n", "dd", function()
      send_to_term("<C-e><C-u>", false)
    end, { buffer = ev.buf, desc = "Clear current fish command line" })

    -- cc: clear entire fish command line and stay in Terminal mode to retype
    vim.keymap.set("n", "cc", function()
      send_to_term("<C-e><C-u>", true)
    end, { buffer = ev.buf, desc = "Change entire fish command line" })


		  end,
		})

		-- Jump TO the terminal and guarantee Terminal-Insert mode
		vim.keymap.set("n", "<C-t>", function()
			for _, win in ipairs(vim.api.nvim_list_wins()) do
				local buf = vim.api.nvim_win_get_buf(win)
				if vim.bo[buf].filetype == "toggleterm" then
					vim.api.nvim_set_current_win(win)
					vim.schedule(function()
						vim.cmd("startinsert") -- This forces Terminal-Insert mode
					end)
					return
				end
			end
			-- If no terminal window is open, create one
			vim.cmd("ToggleTerm")
		end, { noremap = true, silent = true })

		-- Jump AWAY from the terminal back to your editor window
		vim.keymap.set("t", "<C-t>", function()
			vim.cmd("stopinsert")
			vim.cmd("wincmd p")
		end
		, { noremap = true, silent = true })
	end

}
