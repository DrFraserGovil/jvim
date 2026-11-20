return {
	{
		-- git changes in the sign column, plus hunk navigation/staging/blame
		"lewis6991/gitsigns.nvim",
		event = { "BufReadPre", "BufNewFile" },
		opts = {
			on_attach = function(bufnr)
				local gs = require("gitsigns")
				local function map(lhs, rhs, desc) vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = desc }) end
				map("]h", function() gs.nav_hunk("next") end, "Git: next hunk")
				map("[h", function() gs.nav_hunk("prev") end, "Git: previous hunk")
				map("<leader>hs", gs.stage_hunk, "Git: stage hunk (again to unstage)")
				map("<leader>hr", gs.reset_hunk, "Git: reset hunk")
				map("<leader>hp", gs.preview_hunk, "Git: preview hunk")
				map("<leader>hb", gs.blame_line, "Git: blame line")
				map("<leader>hd", gs.diffthis, "Git: diff file against index")
			end,
		},
	},
}
