return {

	{ -- nice pictograms
		"onsails/lspkind.nvim",
	},

	{ -- lsp package manager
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
					require("luasnip.loaders.from_vscode").lazy_load()                             -- friendly-snippets
					require("luasnip.loaders.from_lua").lazy_load({ paths = { vim.g.jvim_root .. "/snippets" } }) -- your own: <jvim repo>/snippets/<filetype>.lua
					-- jump between a snippet's placeholders (Tab stays as cmp-confirm)
					vim.keymap.set({ "i", "s" }, "<M-l>", function() if ls.jumpable(1) then ls.jump(1) end end,
						{ desc = "Snippet: next placeholder" })
					vim.keymap.set({ "i", "s" }, "<M-h>", function() if ls.jumpable(-1) then ls.jump(-1) end end,
						{ desc = "Snippet: previous placeholder" })
				end,
			},
		},
		config = function()
			local cmp = require("cmp")
			cmp.setup({
				view = { entries = "custom", selection_order = "near_cursor", },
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
					{ name = "lazydev" }, -- require("...") module names in Lua files; only exists once lazydev has loaded
					{ name = "nvim_lsp" },
					{ name = "luasnip" },
					{ name = "buffer" },
					{ name = "path" },
				}),
			})
		end,
	},

	{                                        -- configuring the lsp
		"neovim/nvim-lspconfig",
		dependencies = { "hrsh7th/cmp-nvim-lsp" }, -- Prevents the nil error
		config = function()
			-- every server advertises nvim-cmp's completion capabilities (snippets, resolve, etc.)
			vim.lsp.config("*", {
				capabilities = require("cmp_nvim_lsp").default_capabilities(),
			})

			-- Q is global, not buffer-local: Q's built-in meaning (replay the last macro) would silently edit
			-- text in a buffer with no LSP, so it hovers if it can and otherwise just says why it can't
			vim.keymap.set("n", "Q", function()
				if #vim.lsp.get_clients({ bufnr = 0, method = "textDocument/hover" }) > 0 then
					require("pretty_hover").hover() -- lazy loads pretty_hover on first require
				else
					vim.notify("Q: no attached LSP provides hover", vim.log.levels.INFO)
				end
			end, { desc = "LSP: hover" })

			-- the other LSP keys are buffer-local, so they only exist where a server is attached
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("jvim_lsp_keys", { clear = true }),
				callback = function(args)
					local function map(modes, lhs, rhs, desc)
						vim.keymap.set(modes, lhs, rhs, { buffer = args.buf, desc = desc })
					end
					map({ "n", "i" }, "<M-s>", vim.lsp.buf.signature_help, "LSP: signature help")
					map("n", "<C-e>", vim.diagnostic.open_float, "LSP: diagnostic float")
					map("n", "<M-f>", vim.lsp.buf.code_action, "LSP: code actions")
					map("n", "<leader>rn", vim.lsp.buf.rename, "LSP: rename symbol")
					map("n", "<leader>=", function() vim.lsp.buf.format({ async = true }) end, "LSP: format file")
					local moveto = require("functions/moveto")
					for i = 1, 9 do
						map("n", "g" .. i, function() moveto.definition_in(i) end, "LSP: definition in window " .. i)
					end
				end,
			})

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
			})
			vim.lsp.enable("clangd")

			-- LATEX
			vim.lsp.config('texlab', {
				on_attach = function(client, bufnr)
					-- one group per buffer, cleared first, so a re-attach doesn't stack up duplicate autocmds
					local group = vim.api.nvim_create_augroup("jvim_texlab_" .. bufnr, { clear = true })
					vim.api.nvim_create_autocmd("BufWritePre", {
						group = group,
						buf = bufnr,
						callback = function()
							vim.lsp.buf.format({ bufnr = bufnr, id = client.id })
						end,
					})
					-- Build on save, asked for by Neovim rather than texlab's build.onSave (off, below). On Linux texlab
					-- watches the files itself and treats any change in its workspace as a save, so with onSave it tried to
					-- "build" every .py/.lua saved while it was running. texlab still builds the main document when an
					-- included file is saved. Status codes: 0 success, 1 error, 2 failure, 3 cancelled
					vim.api.nvim_create_autocmd("BufWritePost", {
						group = group,
						buf = bufnr,
						callback = function()
							local params = {
								textDocument = { uri = vim.uri.from_buf(bufnr) },
								position = { line = 0, character = 0 }, -- only used for forward search, which is off
							}
							client:request("textDocument/build", params, function(err, result)
								if err then
									vim.notify("texlab build: " .. err.message, vim.log.levels.ERROR)
								elseif result and (result.status == 1 or result.status == 2) then
									vim.notify("texlab build failed (jfglatex)", vim.log.levels.WARN)
								end
							end, bufnr)
						end,
					})
				end,
				settings = {
					texlab = {
						auxDirectory = ".build",
						build = {
							executable = 'jfglatex',
							args = { '-d', '-x', '%f' },
							onSave = false, -- Neovim asks for the build on save instead: see on_attach above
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
			-- Lua (mostly this config): nvim-lspconfig supplies the defaults; lazydev (below) teaches it the vim.* API
			-- and the plugins' modules. Note it has a formatter: <leader>= in a Lua file reformats the whole file
			vim.lsp.enable('lua_ls')
		end,
	},

	{ -- lua_ls support for Neovim config: types for vim.*, and for plugins as they're require()d
		"folke/lazydev.nvim",
		ft = "lua",
		opts = {
			library = {
				-- vim.uv types, only loaded when a file mentions vim.uv
				{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
			},
		},
	},

}
