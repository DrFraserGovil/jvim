-- <C-p> in a fish terminal: edit the current command line in a small popup, then run it (<CR>) or put it
-- back on fish's command line without running it (<S-CR>).
--
-- Nothing is scraped off the screen. The fish half lives outside this repo:
--   ~/.config/fish/conf.d/jvim.fish                       __jvim_send_commandline / __jvim_take_commandline
--   ~/.config/fish/functions/fish_user_key_bindings.fish  binds the three key codes below to them
--
-- There:   fish calls open() over RPC (--remote-expr) with its command line (base64) and a hand-off file path.
-- Back:    Neovim writes the edited text to that file and sends a key code; fish reads the file and deletes it.
--          (Not over RPC: in 0.12 the --remote-expr client prints its result on stderr and terminal setup codes on
--          stdout, so its output can't be piped reliably.)
local M = {}

-- private key codes no terminal sends; they must match the binds in fish_user_key_bindings
local KEY_SEND = "\27[9999~"  -- fish: send the command line to M.open()
local KEY_PLACE = "\27[9998~" -- fish: replace the command line with the hand-off file
local KEY_RUN = "\27[9997~"   -- fish: replace the command line with the hand-off file, then execute it

local pending = nil           -- the terminal that pressed <C-p>: { win, chan }

-- called by the <C-p> mapping in a terminal buffer: ask fish for its command line
function M.request(buf)
	local chan = vim.b[buf].terminal_job_id
	if not chan then return end
	pending = { win = vim.api.nvim_get_current_win(), chan = chan }
	vim.fn.chansend(chan, KEY_SEND)
end

-- called by fish (__jvim_send_commandline) with its command line and the file to hand the result back through.
-- Returns "" at once: fish isn't kept waiting, and --remote-expr prints nothing into the terminal
function M.open(b64, file)
	local term = pending
	pending = nil
	if not term or not vim.api.nvim_win_is_valid(term.win) then return "" end
	local text = (vim.base64.decode(b64 or ""):gsub("\n$", "")) -- `commandline` ends with a newline

	vim.schedule(function()
		local lines = vim.split(text, "\n", { plain = true })
		local buf = vim.api.nvim_create_buf(false, true)
		vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
		vim.bo[buf].bufhidden = "wipe"
		vim.bo[buf].filetype = "fish"

		-- one line high, growing up to 10 lines for multi-line commands; centred vertically in the terminal window
		local function geometry()
			local height = math.min(vim.api.nvim_buf_line_count(buf), 10)
			local border = 2 -- the border (winborder) adds a row above and below
			local row = math.max(math.floor((vim.api.nvim_win_get_height(term.win) - height - border) / 2), 0)
			return { relative = "win", win = term.win, row = row, col = 1, height = height }
		end
		local win = vim.api.nvim_open_win(buf, true, vim.tbl_extend("force", geometry(), {
			width = math.max(vim.api.nvim_win_get_width(term.win) - 4, 20),
			style = "minimal",
			title = " fish   <CR> run · <S-CR> place · q cancel ",
			title_pos = "center",
		}))
		vim.wo[win].wrap = false -- long commands scroll sideways, like a command line

		-- re-centre as lines are added or removed, so it grows equally up and down
		vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
			buffer = buf,
			callback = function()
				if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_set_config(win, geometry()) end
			end,
		})

		local closed = false
		local function close()
			if closed then return end
			closed = true
			if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
		end

		-- key: KEY_RUN or KEY_PLACE. Always runs in normal mode (see the mappings below), so the startinsert at the
		-- end reliably enters terminal mode
		local function submit(key)
			local edited = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
			close()
			if not vim.api.nvim_win_is_valid(term.win) then return end
			vim.api.nvim_set_current_win(term.win)
			-- the file must be complete before fish is told to read it
			local fd, err = io.open(file, "w")
			if not fd then
				return vim.notify("termedit: can't write " .. file .. ": " .. err, vim.log.levels.ERROR)
			end
			fd:write(edited)
			fd:close()
			vim.fn.chansend(term.chan, key)
			vim.cmd("startinsert") -- terminal mode, so the result (or the placed command) is live
		end
		M._submit = { run = function() submit(KEY_RUN) end, place = function() submit(KEY_PLACE) end }

		local function cancel()
			close()
			if vim.api.nvim_win_is_valid(term.win) then vim.api.nvim_set_current_win(term.win) end
		end

		local function map(modes, lhs, fn, desc)
			vim.keymap.set(modes, lhs, fn, { buffer = buf, nowait = true, desc = desc })
		end
		-- <Esc> first, as keys rather than stopinsert: it is processed before the <Cmd>, so insert mode has definitely
		-- ended when submit runs. (stopinsert only takes effect after the mapping, so submit could race it and the
		-- final startinsert got cancelled, leaving the terminal in normal mode.) In normal mode the <Esc> is harmless
		local function submit_keys(which)
			return "<Esc><Cmd>lua require('functions/termedit')._submit." .. which .. "()<CR>"
		end
		vim.keymap.set({ "n", "i" }, "<CR>", submit_keys("run"),
			{ buffer = buf, nowait = true, desc = "Run the command in the terminal" })
		vim.keymap.set({ "n", "i" }, "<S-CR>", submit_keys("place"),
			{ buffer = buf, nowait = true, desc = "Put the command on fish's command line" })
		map("n", "q", cancel, "Cancel")
		map("n", "<Esc>", cancel, "Cancel")

		-- leaving the popup any other way (window jump, mouse) cancels it
		vim.api.nvim_create_autocmd("WinLeave", {
			buffer = buf,
			once = true,
			callback = function() vim.schedule(close) end,
		})

		vim.api.nvim_win_set_cursor(win, { #lines, #lines[#lines] })
		vim.cmd("startinsert!") -- insert mode, at the end of the line
	end)
	return ""
end

return M
