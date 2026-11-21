-- Escape remap: <C-space> is the one "get out" key everywhere (insert, visual, terminal, and Telescope)
vim.keymap.set("i", "jj", "<Esc>", { desc = "Leave insert mode without reaching for Esc" })
vim.keymap.set("i", "<C-space>", "<Esc>", { desc = "Leave insert mode (the universal get-out key)" })
vim.keymap.set("x", "<C-space>", "<Esc>", { desc = "Leave visual mode (the universal get-out key)" })
vim.keymap.set("t", "<C-space>", "<C-\\><C-n>",
	{ desc = "Leave terminal mode, to scroll or copy output (the universal get-out key)" })
local directional_modes = { "n", "x", "o" } -- x not v: v also covers select mode (snippet placeholders), where typed keys must replace text

-- Remap HJKL to be powerful versions of hjkl
vim.keymap.set(directional_modes, "H", "^",
	{ desc = "Start of line (soft): first non-blank character. Hard is | (built-in)" })
vim.keymap.set(directional_modes, "J", "L", { desc = "Far down: bottom of the screen" })
vim.keymap.set(directional_modes, "K", "H", { desc = "Far up: top of the screen" })
vim.keymap.set(directional_modes, "L", "g_", { desc = "End of line (soft): last non-blank character. Hard is \\" })

-- line wrapping remaps for gj/gk and j/k that keep working when given counts
-- no remap: gj/gk are built-ins, and remapping would feed the g into which-key's g trigger and loop forever
vim.keymap.set({ "n", "x" }, "j", function()
	return vim.v.count > 0 and "j" or "gj"
end,
	{ expr = true, silent = true, desc =
	"Down a screen line through wrapped text; with a count, real lines (so relative numbers work)" })

vim.keymap.set({ "n", "x" }, "k", function()
	return vim.v.count > 0 and "k" or "gk"
end,
	{ expr = true, silent = true, desc =
	"Up a screen line through wrapped text; with a count, real lines (so relative numbers work)" })

-- Send 'x' to the black hole, we rarely want to yank it!
vim.keymap.set('n', 'x', '"_x',
	{ noremap = true, silent = true, desc = "Delete a character without overwriting the clipboard" })
-- Reassign unused or duplicated keys to more useful things
vim.keymap.set(directional_modes, "£", "#",
	{ desc = "Search backwards for the word under the cursor (# where a US keyboard has it, on shift-3)" })
vim.keymap.set(directional_modes, "\\", "$",
	{ desc = "End of line (hard): the very end, including trailing whitespace. Soft is L" })
vim.keymap.set({ "n", "x" }, "0", "\"0p",
	{ desc = "Paste the last yank, even after deletes/changes have overwritten the clipboard" })
vim.keymap.set("n", "$", "za", { desc = "Toggle the fold under the cursor" }) -- built-in fold commands: no remap (which-key watches z)
vim.keymap.set("n", "^", "zR", { desc = "Open all folds" })                  -- built-in fold commands: no remap (which-key watches z)
vim.keymap.set("n", "_", "zM", { desc = "Close all folds" })                 -- built-in fold commands: no remap (which-key watches z)
vim.keymap.set("n", "U", "<C-r>", { desc = "Redo: the partner of u (undo)" })

-- Swap ` and . (Mark jump vs Repeat action)
-- mark jumps are motions, so they also apply in operator-pending/visual (d.a); repeat only exists in normal mode
vim.keymap.set({ "n", "o", "x" }, ".", "`", { desc = "Jump to a mark's exact position (line and column)" })
vim.keymap.set("n", "`", ".", { desc = "Repeat the last change" })

-- Swap ' and , (Line mark jump vs Inline find character reverse) -- both are motions, so swap everywhere
vim.keymap.set({ "n", "o", "x" }, ",", "'", { desc = "Jump to a mark's line" })
vim.keymap.set({ "n", "o", "x" }, "'", ",", { desc = "Repeat the last f/t/F/T search, backwards" })

-- Swap forward and backward to batch right/left pattern
vim.keymap.set("n", "<C-i>", "<C-o>", { desc = "Jump back through the jump list (i is left of o: left = back)" })
vim.keymap.set("n", "<C-o>", "<C-i>", { desc = "Jump forward through the jump list (o is right of i: right = forward)" })

-- basic indent
vim.keymap.set("n", "<M-]>", ">>", { desc = "Indent the line" })
vim.keymap.set("n", "<M-[>", "<<", { desc = "Unindent the line" })
vim.keymap.set("x", "<M-]>", ">gv", { desc = "Indent the selection, keeping it selected to repeat" })
vim.keymap.set("x", "<M-[>", "<gv", { desc = "Unindent the selection, keeping it selected to repeat" })

-- set insert mode ctrl-v: insert the clipboard literally at the cursor (works at column 0, no auto-indent mangling)
vim.keymap.set("i", "<C-v>", "<C-r><C-o>+", { desc = "Paste the clipboard as-is, without auto-indent mangling it" })
vim.keymap.set("i", "<C-x>", "<C-v>", { desc = "Insert the next key literally (what <C-v> did before it became paste)" })
