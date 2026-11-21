return {
	{
		dir = "~/Documents/Code/cortex/editor/nvim",
		name = "cortex",
		lazy = false, -- the .ctx filetype rule must exist before the first note opens
		config = function()
			require("cortex").setup({
				cmd = { "/home/frasergj/Tools/cortex", "lsp" }, -- only if Neovide can't find cortex
			})
			-- gd for "go to the linked note" in notes (in Neovim 0.11, gd isn't an LSP mapping by default)
			vim.api.nvim_create_autocmd("FileType", {
				pattern = "cortex",
				callback = function(args)
					vim.keymap.set("n", "gd", vim.lsp.buf.definition,
						{ buffer = args.buf, desc = "CorTeX: go to the linked note" })
				end,
			})
		end,
	},
	{
		dir = "~/docs/Code/nvim-form",
		lazy = false,
		keys = {
			{ "<C-h>",      "<Cmd>Form edit<CR>",      desc = "Form edit" },
			{ "<leader>fn", "<Cmd>Form new<CR>",       desc = "Form new" },
			{ "<leader>fe", "<Cmd>Form edit<CR>",      desc = "Form edit" },
			{ "<leader>fE", "<Cmd>Form edit-top<CR>",  desc = "Form edit-top" },
			{ "<leader>fd", "<Cmd>Form duplicate<CR>", desc = "Form duplicate" },
			-- these two use ':' on purpose: they leave the command line open for you to type the argument
			{ "<leader>fN", ":Form note ",             desc = "Form cortex note" },
			{ "<leader>fD", ":Form duplicate-from ",   desc = "Form duplicate-from" },
		},
		config = function()
			require("form").setup({
				preview = "none",
			})
		end,
	},
}
