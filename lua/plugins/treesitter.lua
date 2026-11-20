return {
	{
		-- parser manager (main branch). Folding (base.lua), highlighting (functions/treesitter.lua) and
		-- comment/text-only spellcheck all depend on these parsers. lua, markdown, vim, vimdoc and query ship with Neovim.
		-- The main branch needs the tree-sitter CLI to build parsers (~/.cargo/bin/tree-sitter)
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false, -- the main branch does not support lazy-loading
		build = ":TSUpdate",
		config = function()
			-- async, and a no-op for parsers already installed
			require("nvim-treesitter").install({ "c", "cpp", "doxygen", "latex", "python", "rst" })
		end,
	},
}
