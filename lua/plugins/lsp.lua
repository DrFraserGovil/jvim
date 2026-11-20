return {

	{ 	-- nice pictograms
		"onsails/lspkind.nvim",
	},

	{   -- lsp package manager
		"mason-org/mason.nvim",
		opts = {}
	},

	{ -- lsp completion engine
		"hrsh7th/nvim-cmp",
		dependencies = {
			"hrsh7th/cmp-buffer",
			"hrsh7th/cmp-path",
			"saadparwaiz1/cmp_luasnip",
			{
				"L3MON4D3/LuaSnip",
				version = "v2.*",
				dependencies = { "rafamadriz/friendly-snippets" }, -- preset snippets for latex, cpp, python, rst, ...
				config = function()
					local ls = require("luasnip")
					require("luasnip.loaders.from_vscode").lazy_load() -- friendly-snippets
					require("luasnip.loaders.from_lua").lazy_load({ paths = { vim.g.jvim_root .. "/snippets" } }) -- your own: <jvim repo>/snippets/<filetype>.lua
					-- jump between a snippet's placeholders (Tab stays as cmp-confirm)
					vim.keymap.set({ "i", "s" }, "<M-l>", function() if ls.jumpable(1) then ls.jump(1) end end, { desc = "Snippet: next placeholder" })
					vim.keymap.set({ "i", "s" }, "<M-h>", function() if ls.jumpable(-1) then ls.jump(-1) end end, { desc = "Snippet: previous placeholder" })
				end,
			},
		},
		config = function()
			local cmp = require("cmp")
			cmp.setup({
				view = {entries = "custom", selection_order="near_cursor",},
				window = {
					completion = {
						-- winhighlight = "Normal:Pmenu,FloatBorder:Pmenu,Search:None",
						col_offset = -3,
						side_padding = 0,
					},
				},
				formatting = {
					fields = { "icon", "abbr", "menu", "kind" },
					format = function(entry, vim_item)
						local lspkind = require("lspkind")
						local kind = lspkind.cmp_format({ mode = "symbol_text", maxwidth = 50 })(entry, vim_item)
						kind.icon = " " .. (kind.icon or "") .. "  "
						kind.kind = "   (" .. (kind.kind or "") .. ")"

						return kind
					end,
				},
				snippet = {
					expand = function(args)
						require("luasnip").lsp_expand(args.body) -- LuaSnip handles LSP snippets too, so one set of jump keys for both
					end,
				},
				mapping = cmp.mapping.preset.insert({
					["<C-Tab>"] = cmp.mapping.complete(),
					-- one key to "carry on": accept the menu if it's showing, else next snippet placeholder, else a normal Tab
					["<Tab>"] = cmp.mapping(function(fallback)
						local ls = require("luasnip")
						if cmp.visible() then
							cmp.confirm({ select = true })
						elseif ls.locally_jumpable(1) then
							ls.jump(1)
						else
							fallback()
						end
					end, { "i", "s" }),
					["<S-Tab>"] = cmp.mapping(function(fallback)
						local ls = require("luasnip")
						if ls.locally_jumpable(-1) then ls.jump(-1) else fallback() end
					end, { "i", "s" }),
					["<C-q>"] = cmp.mapping.abort()
				}),
				sources = cmp.config.sources({
					{ name = "nvim_lsp" },
					{ name = "luasnip" },
					{ name = "buffer" },
					{ name = "path" },
				}),
			})
		end,
	},

	{ -- configuring the lsp
		"neovim/nvim-lspconfig",
		dependencies = { "hrsh7th/cmp-nvim-lsp" }, -- Prevents the nil error
		config = function()

			--- CPP/CLANGD

			vim.api.nvim_create_autocmd("BufWritePre", {
				pattern = { "*.cpp", "*.h", "*.hpp", "*.c" },
				callback = function()
					vim.lsp.buf.format({ async = false }) -- Must be synchronous to finish before the write completes
				end,
			})
			vim.lsp.config("clangd", {
				cmd = { 
					"clangd", 
					"--compile-commands-dir=.build", 
					"--background-index",
					-- Equivalent to Completion.ArgumentLists: FullPlaceholders
					"--completion-style=detailed",
					-- Equivalent to Completion.HeaderInsertion: Never
					"--header-insertion=never"
				},
				root_markers = { ".git", "compile_commands.json" },
				capabilities = require("cmp_nvim_lsp").default_capabilities(),
			})
			vim.lsp.enable("clangd")

			-- LATEX
			vim.lsp.config('texlab', {
				on_attach = function(client, bufnr)
					vim.api.nvim_create_autocmd("BufWritePre", {
						buffer = bufnr,
						callback = function()
							vim.lsp.buf.format({ bufnr = bufnr, id = client.id })
						end,
					})
				end,
				settings = {
					texlab = {
						auxDirectory = ".build",
						build = {
							executable = 'jfglatex',
							args = { '-d','-x','%f' },
							onSave = true,
							forwardSearchAfter = false,
						},
						chktex = {
							onOpenAndSave = true,
							onEdit = false,
						},
						diagnosticsDelay = 300,
						latexFormatter = 'latexindent',
						formatterLineLength = 80,
						experimental = {
							mathEnvironments = { "spalign" },
						},
					},
				},
			})
			vim.lsp.enable('texlab')
			-- python / basedpyright
			vim.lsp.config('basedpyright', {
				settings = {
					basedpyright = {
						disableOrganizeImports = true, -- ruff does import sorting
						analysis = {
							typeCheckingMode = "basic", -- drops default mode from 'all'/'recommended' down to sensible defaults
							-- per-rule overrides must live in diagnosticSeverityOverrides (keys are case-sensitive)
							diagnosticSeverityOverrides = {
								reportUnknownMemberType = "none",
								reportUnknownVariableType = "none",
								reportUnknownArgumentType = "none",
								reportUnknownLambdaType = "none",
							},
						},
					},
				},
			})
			vim.lsp.enable('basedpyright')
			-- python / ruff: formatting, linting & import sorting (basedpyright does types)
			vim.lsp.config('ruff', {
				on_attach = function(client)
					client.server_capabilities.hoverProvider = false -- leave hover to basedpyright
				end,
			})
			vim.lsp.enable('ruff')
			-- Sphinx/rst
			vim.lsp.config('esbonio', {
				cmd = { vim.fn.stdpath('data') .. "/mason/bin/esbonio", "server" },
				filetypes = { 'rst' },
				root_markers = { 'conf.py', 'Makefile', 'make.bat' },
				settings = {
					esbonio = {
						sphinx = {
							pythonCommand = { vim.fn.expand("~/pysphere/bin/python3") },
							buildCommand = { "sphinx-build", "-M", "html", ".", "_build" },
						}
					}
				}
			})
			vim.lsp.enable('esbonio')
		end,
	},

}

