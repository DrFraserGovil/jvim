-- harpoon2, plus jvim's helpers for it: toggle a file in/out of the list, jump to a slot (reusing a window that
-- already shows it), and a tabline listing the slots

-- A path made absolute with symlinks resolved, so ~/docs/... and ~/Documents/... compare equal
local function real(path)
	return vim.uv.fs_realpath(vim.fn.fnamemodify(path, ":p")) or path
end

-- Every occupied slot, in order. harpoon2 leaves a gap (nil) where an item is removed, and ipairs stops at the first gap, so
-- nothing should loop over list.items directly
local function slots(list)
	local out = {}
	for i = 1, list:length() do
		local item = list:get(i)
		if item then table.insert(out, { index = i, item = item }) end
	end
	return out
end

-- Closes the gaps, so later files move up a slot (remove the call in toggle_add to keep slot numbers fixed instead)
local function compact(list)
	local items = {}
	for _, slot in ipairs(slots(list)) do table.insert(items, slot.item) end
	list.items, list._length = items, #items
end

local function clear()
	require("harpoon"):list():clear()
	vim.cmd("redrawtabline")
	print("Whales away!")
end

local function toggle_add()
	local list = require("harpoon"):list()
	local current = real(vim.api.nvim_buf_get_name(0))
	for _, slot in ipairs(slots(list)) do
		if real(slot.item.value) == current then
			list:remove_at(slot.index)
			compact(list)
			print("Harpoon detached")
			vim.cmd("redrawtabline")
			return
		end
	end
	list:add()
	print("Harpoon launched")
	vim.cmd("redrawtabline")
end

-- Jumps to slot idx: to the window already showing it if there is one, else opens it here
local function smart_select(idx)
	local list = require("harpoon"):list()
	local item = list:get(idx)
	if not item then return end
	local target = real(item.value)
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if real(vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(win))) == target then
			vim.api.nvim_set_current_win(win)
			return
		end
	end
	list:select(idx)
end

-- The slots as a tabline, the active one highlighted
local function tabline()
	local current_path = real(vim.api.nvim_buf_get_name(0))
	local s = ""
	for _, slot in ipairs(slots(require("harpoon"):list())) do
		local file_name = vim.fn.fnamemodify(slot.item.value, ":t")
		if file_name == "" then file_name = "[No Name]" end
		local group = real(slot.item.value) == current_path and "%#TabLineSel#" or "%#TabLine#"
		s = s .. group .. " [" .. slot.index .. "] " .. file_name .. " "
	end
	-- fill the rest of the bar with the standard background colour
	return s .. "%#TabLineFill#"
end

return {
	{
		"ThePrimeagen/harpoon",
		branch = "harpoon2",
		lazy = false, -- the tabline shows the list from startup
		dependencies = { "nvim-lua/plenary.nvim" },
		keys = {
			{ "<M-a>", toggle_add, desc = "Harpoon: toggle this buffer in the list" },
			{ "<M-l>", function() local harpoon = require("harpoon"); harpoon.ui:toggle_quick_menu(harpoon:list()) end, desc = "Harpoon: toggle menu" },
			{ "<M-1>", function() smart_select(1) end, desc = "Harpoon: slot 1" },
			{ "<M-2>", function() smart_select(2) end, desc = "Harpoon: slot 2" },
			{ "<M-3>", function() smart_select(3) end, desc = "Harpoon: slot 3" },
			{ "<M-4>", function() smart_select(4) end, desc = "Harpoon: slot 4" },
		},
		config = function()
			-- save_on_toggle: edits made in the quick menu are kept even when it's closed with <Esc>
			require("harpoon"):setup({ settings = { save_on_toggle = true } })

			vim.api.nvim_create_user_command("HarpoonRelease", clear, { nargs = 0, desc = "Harpoon: clear the list" })
			vim.api.nvim_create_user_command("HarpoonToggle", toggle_add, { nargs = 0, desc = "Harpoon: toggle this buffer in the list" })

			vim.opt.showtabline = 2 -- always show the tabline
			_G.get_harpoon_tabline = tabline -- the tabline option can only call a global
			vim.opt.tabline = "%!v:lua.get_harpoon_tabline()"
		end,
	},
}
