return {
	{
		-- close buffers without closing their windows
		"famiu/bufdelete.nvim",
		cmd = { "Bdelete", "Bwipeout" },
		keys = {
			{ "ZZ",        "<Cmd>w<CR><Cmd>Bdelete<CR>", desc = "Save and close buffer (keep window)" },
			{ "<leader>d", "<Cmd>Bdelete<CR>",           desc = "Close buffer (keep window)" },
		},
	},
}
