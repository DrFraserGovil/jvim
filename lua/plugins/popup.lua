return {
	{
		"Fildo7525/pretty_hover",
		event = "LspAttach",
		opts = {}, -- Q (hover) is mapped in plugins/lsp.lua
	},
	{
		"MeanderingProgrammer/render-markdown.nvim",
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		opts = {
			heading = {
				icons = { "" },
			},
			code = {
				language = false,
			},
			overrides = {
				buftype = {
					nofile = {
						anti_conceal = { enabled = false },
					},
				},
			},
		},
	},
}
