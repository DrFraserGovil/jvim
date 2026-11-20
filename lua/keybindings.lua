-- Core keybindings: ones that don't depend on a plugin or on an LSP being attached.
--
-- WHERE THE OTHER KEYBINDINGS LIVE
--   remaps.lua               reassigned built-in keys (HJKL, .`, ,', 0, $^_, <C-i>/<C-o>, jj, ...)
--   plugins/lsp.lua          LSP: Q (global; hover or a message, never the built-in macro replay),
--                            <M-s>, <M-f>, <C-e>, <leader>rn, <leader>=, g1-g9 (buffer-local, on LspAttach),
--                            completion menu (<Tab>, <C-Tab>, <C-q>), snippet jumps (<M-h>/<M-l> in insert)
--   plugins/telescope.lua    <leader>f{f,g,h}, <leader>b, <leader>g, <leader>z, z=
--   plugins/harpoon.lua      <M-a>, <M-l>, <M-1>-<M-4>
--   plugins/trouble.lua      <M-e>, <M-t>
--   plugins/terminal.lua     <C-t>, <C-S-t>, and terminal-buffer keys (i, a, dd, cc, <C-p>)
--   plugins/cortex.lua       Form: <C-h>, <leader>f{n,e,E,d,N,D}; gd in cortex notes
--   plugins/gitsigns.lua     ]h, [h, <leader>h*
--   plugins/functions.lua    ZZ, <leader>d (bufdelete)
--   plugins/auto-session.lua <M-O>
--   plugins/oil.lua          -
-- Pause after a prefix to see them all (which-key), or search them with :Telescope keymaps.

local directional_modes = { "n", "x", "o" } -- x not v: v also covers select mode (snippet placeholders)
-- Join and break lines
	vim.keymap.set("n", "<leader>j", "J", { desc = "Join lines" })
	vim.keymap.set("n", "<leader>k", "i<CR><Esc>k$", { desc = "Break line at cursor" })
	vim.keymap.set("n", "<leader><CR>", "$o{<CR>}<ESC>O", { desc = "Open a { } block below" })

-- Mode fixes
	vim.keymap.set("i", "<Space>","<Space><C-g>u",{noremap=true, desc = "Space, with an undo point: u undoes a word at a time, not the whole insert"})

-- Insert lines: truly empty (no trailing whitespace); the indent is applied when you start typing (below)
	-- special buffers (quickfix, q:, etc.) keep their own <CR>
	local function open_line(key)
		return function()
			if vim.bo.buftype ~= "" then return "<CR>" end
			return key .. "<Esc>"
		end
	end
	vim.keymap.set("n", "<CR>",   open_line("o"), { expr = true, desc = "Add an empty line below, staying in normal mode (spacing out code)" })
	vim.keymap.set("n", "<S-CR>", open_line("O"), { expr = true, desc = "Add an empty line above, staying in normal mode (spacing out code)" })
	vim.keymap.set("x", "<CR>",   "<Esc>o<Esc>gv", { desc = "Add an empty line below the selection, keeping it selected" })
	vim.keymap.set("x", "<S-CR>", "<Esc>O<Esc>gv", { desc = "Add an empty line above the selection, keeping it selected" })

-- On a blank line, i/a/A start inserting at the correct indent rather than column 0
	-- "_ keeps the cleared line out of the clipboard; a count (3i...) falls through to the normal key
	-- only in normal file buffers: special buffers (terminal, oil, help, ...) keep their own i/a/A
	for _, key in ipairs({ "i", "a", "A" }) do
		vim.keymap.set("n", key, function()
			if vim.v.count == 0 and vim.bo.buftype == "" and vim.bo.modifiable
				and vim.api.nvim_get_current_line():match("^%s*$") then
				return '"_cc'
			end
			return key
		end, { expr = true, desc = "Insert (" .. key .. "), at the correct indent when the line is blank" })
	end

-- Move lines
	vim.keymap.set("n", "<M-j>", "<Cmd>m .+1<CR>==", { desc = "Move line down" })
	vim.keymap.set("n", "<M-k>", "<Cmd>m .-2<CR>==", { desc = "Move line up" })
	vim.keymap.set("x", "<M-j>", "<Esc><Cmd>'<,'>m '>+1<CR>gv=gv", { desc = "Move selection down" })
	vim.keymap.set("x", "<M-k>", "<Esc><Cmd>'<,'>m '<-2<CR>gv=gv", { desc = "Move selection up" })

	local duplicate = require("functions/duplicate")
	vim.keymap.set("n", "<M-J>", duplicate.line_down, { desc = "Duplicate line down" })
	vim.keymap.set("n", "<M-K>", duplicate.line_up, { desc = "Duplicate line up" })
	vim.keymap.set("x", "<M-J>", duplicate.block_down, { desc = "Duplicate selection down (cursor on original, now below)" })
	vim.keymap.set("x", "<M-K>", duplicate.block_up, { desc = "Duplicate selection up (cursor stays on original)" })


-- File saving
	vim.keymap.set("i", "<C-s>","<Esc><Cmd>w<CR>", { desc = "Save" })
	vim.keymap.set(directional_modes, "<C-s>","<Esc><Cmd>w<CR>", { desc = "Save" })
	vim.keymap.set("n", "<leader>w", "<Cmd>w<CR>", { desc = "Save" })

-- Whole document operations
	vim.keymap.set("n", "<leader>y", "<Cmd>%y<CR>", { desc = "Yank whole file" })
	vim.keymap.set("n", "<leader>a", "ggVG", { desc = "Select whole file" })
	vim.keymap.set("n", "<leader>n", "<Cmd>noh<CR>", { desc = "Clear search highlight" })

	local togglewrap = require("functions/togglewrap")
	vim.keymap.set("n", "<M-z>", togglewrap.togglewrap, { desc = "Toggle line wrap" })

-- Window  and buffer navigation
	local moveto = require("functions/moveto")
	for i = 1, 9 do
		vim.keymap.set("n", "<C-" .. i .. ">", i .. "<C-w>w", { desc = "Go to window " .. i })
		vim.keymap.set("t", "<C-" .. i .. ">", "<C-\\><C-o>" .. i .. "<C-w>w", { desc = "Go to window " .. i })
		vim.keymap.set("i", "<C-" .. i .. ">", "<Esc>" .. i .. "<C-w>w", { desc = "Go to window " .. i })
		vim.keymap.set("n","<leader>m" .. i, function() moveBuffer(i) end, { desc = "Move buffer to window " .. i })
	end
	vim.keymap.set("n","ge","<Cmd>bn<CR>", { desc = "Next buffer" })
	vim.keymap.set("n","gE","<Cmd>bp<CR>", { desc = "Previous buffer" })

	local headerview = require("functions/headerview")
	vim.keymap.set("n", "<M-h>", headerview.organize_cpp_split, { desc = "C++: header and source side by side" })

	vim.keymap.set("n","<c-\\>","<Cmd>vs<CR><Cmd>bp<CR><C-w>l",{desc= "Split window vertically without duplicating the buffer"})

--Comments & folding
	vim.keymap.set("i","<C-/>","<Esc>gcc",{remap=true, desc = "Toggle comment"})
	vim.keymap.set("n","<C-/>","gcc",{remap=true, desc = "Toggle comment"})
	vim.keymap.set("x","<C-/>","gcgv",{remap=true, desc = "Toggle comment"})

-- zooming (Neovide)
	vim.g.neovide_scale_factor = 1.0

	local function change_scale_factor(delta)
		vim.g.neovide_scale_factor = vim.g.neovide_scale_factor * delta
	end

	vim.keymap.set({"n","i","v"}, "<C-=>", function() change_scale_factor(1.05) end, { desc = "Increase font size" })
	vim.keymap.set({"n","i","v"}, "<C-->", function() change_scale_factor(1 / 1.05) end, { desc = "Decrease font size" })
	vim.keymap.set({"n","i","v"}, "<C-0>", function() vim.g.neovide_scale_factor = 1.0 end, { desc = "Reset font size" })
