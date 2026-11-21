return {
	{
		-- Anything run in a Neovim terminal that opens $EDITOR (git commit, git rebase -i, fish's <M-e>, crontab -e)
		-- opens the file in this instance instead of a second Neovim nested inside the terminal.
		-- Commit/rebase messages block until their buffer is closed (ZZ / <leader>d), then git carries on.
		"willothy/flatten.nvim",
		lazy = false,
		priority = 1001, -- must load before everything else: in the nested instance it hands off and exits early
		opts = {
			window = {
				open = "alternate", -- the window you were in before the terminal, not the terminal's own window
			},
		},
	},
}
