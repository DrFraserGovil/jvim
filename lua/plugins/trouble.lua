return {
	{
		"folke/trouble.nvim",
		cmd = "Trouble",
		keys = {
			{ "<M-e>", "<Cmd>Trouble mixed toggle<CR>", desc = "Trouble: quickfix + diagnostics" },
			{ "<M-t>", "<Cmd>Trouble todo toggle<CR>",  desc = "Trouble: todo comments" },
		},
		opts = {
			focus = true,
			modes = {
				mixed = {
					sections = { "qflist", "diagnostics" },
				},
			},
		},
	},
}
