return {
	{
		-- edit directories as buffers: rename/move/delete files by editing text, then :w
		"stevearc/oil.nvim",
		lazy = false, -- needed to take over from netrw when opening a directory
		dependencies = { "nvim-tree/nvim-web-devicons" },
		opts = {
			default_file_explorer = true,
			view_options = { show_hidden = true },
		},
		keys = {
			{ "-", "<cmd>Oil<cr>", desc = "Oil: open the current file's directory" }, -- replaces the rarely used native '-' (line up)
		},
	},
}
