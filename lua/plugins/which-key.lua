return {
	{
		-- pause after a prefix key (e.g. <leader>) to see what can follow, using each mapping's desc
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {
			delay = 400, -- ms before the popup appears, so fast typing never sees it
			plugins = {
				-- the marks popup triggers on ` and ', which jvim has swapped (` is repeat), and marks.nvim covers marks anyway
				marks = false,
				-- which-key would otherwise take over z= (it loads after telescope); z= is the Telescope spell picker
				spelling = { enabled = false },
			},
		},
	},
}
