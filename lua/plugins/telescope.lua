return {
	{
		'nvim-telescope/telescope.nvim',
		version = '*',
		dependencies = {
			'nvim-lua/plenary.nvim',
			"nvim-telescope/telescope-ui-select.nvim",
			{ 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' }, -- compiled C sorter; needs make + a C compiler
			'folke/todo-comments.nvim',                            -- Ensure this is listed as a dependency
		},
		config = function()
			local telescope = require("telescope")
			local builtin = require('telescope.builtin')

			-- stolen from jesseleite on nvim-telescope #1048 as a workaround to select or or multiple files
			local select_one_or_multi = function(prompt_bufnr)
				local picker = require('telescope.actions.state').get_current_picker(prompt_bufnr)
				local multi = picker:get_multi_selection()
				if not vim.tbl_isempty(multi) then
					require('telescope.actions').close(prompt_bufnr)
					for _, j in pairs(multi) do
						if j.path ~= nil then
							vim.cmd(string.format('%s %s', 'edit', j.path))
						end
					end
				else
					require('telescope.actions').select_default(prompt_bufnr)
				end
			end

			telescope.setup({
				defaults = {
					initial_mode = "insert",
					mappings = {
						i = {
							["<C-Space>"] = function() vim.cmd("stopinsert") end,
							["<CR>"] = select_one_or_multi,
						},
						n = {
							["<C-Space>"] = "close",
							["q"] = "close",
							["<CR>"] = select_one_or_multi,
							["<Space>"] = { select_one_or_multi, type = "action", opts = { nowait = true } },
							['<c-d>'] = require('telescope.actions').delete_buffer,
						},
					},
				},
				pickers = {
					buffers = { initial_mode = "normal", sort_mru = true, ignore_current_buffer = true },
					git_status = { initial_mode = "normal" },
					spell_suggest = { initial_mode = "normal", theme = "cursor" }, -- small popup at the word; <C-Space>/q closes
				},
				extensions = {
					["ui-select"] = { require("telescope.themes").get_dropdown({ initial_mode = "normal" }) },
				},
			})
			pcall(telescope.load_extension, "fzf") -- pcall: falls back to the Lua sorter if the build hasn't run yet
			telescope.load_extension("ui-select")

			-- Keymaps
			vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Telescope find files' })
			vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })
			vim.keymap.set('n', '<leader>b', builtin.buffers, { desc = 'Telescope buffers' })
			vim.keymap.set('n', '<leader>g', builtin.git_status, { desc = 'Telescope git status' })
			vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Telescope help tags' })
			vim.keymap.set('n', '<leader>fr', builtin.lsp_references, { desc = 'Telescope LSP references: everywhere the symbol under the cursor is used' })
			vim.keymap.set('n', '<leader>fs', builtin.lsp_document_symbols, { desc = 'Telescope LSP symbols in this file: jump to a function/class by name' })
			vim.keymap.set('n', 'z=', builtin.spell_suggest, { desc = 'Spelling suggestions (Telescope)' })
			vim.keymap.set('n', '<leader>z', builtin.spell_suggest, { desc = 'Spelling suggestions (Telescope)' })
		end,
	},

	{
		"folke/todo-comments.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = {
			search = {
				command = "rg",
				args = {
					"--color=never",
					"--no-heading",
					"--with-filename",
					"--line-number",
					"--column",
					"--glob=!**/_build/**", -- This is the exclusion flag
				},
			},
			highlight = {
				comments_only = false,
			}
		},
		config = function(_, opts)
			require("todo-comments").setup(opts) -- pass the same opts you use in your real spec, if any
			local function todo_custom(picker_opts)
				-- local Config =
				local Config = require("todo-comments.config")
				-- if not Config.loaded then
				-- 	require("todo-comments").setup(opts) -- pass the same opts you use in your real spec, if any
				-- end

				local Highlight = require("todo-comments.highlight")
				local make_entry = require("telescope.make_entry")
				local pickers = require("telescope.builtin")
				local entry_display = require("telescope.pickers.entry_display")

				opts = picker_opts or {}
				opts.vimgrep_arguments = { Config.options.search.command }
				vim.list_extend(opts.vimgrep_arguments, Config.options.search.args)
				opts.search = Config.search_regex(vim.tbl_keys(Config.keywords))
				opts.prompt_title = "To-Do List"
				opts.use_regex = true

				local entry_maker = make_entry.gen_from_vimgrep(opts)

				-- columns: icon | todo text (flexible) | file:line (fixed width)
				local ICON_WIDTH = 2
				local LOC_WIDTH = 15
				local SEP_COUNT = 2 -- two separators between your 3 columns

				local displayer = entry_display.create({
					separator = " ",
					items = {
						{ width = ICON_WIDTH },
						{
							width = function(_, max_columns, _)
								return max_columns - ICON_WIDTH - LOC_WIDTH - SEP_COUNT
							end
						},
						{ width = LOC_WIDTH, right_justify = true },
					},
				})

				opts.entry_maker = function(line)
					local ret = entry_maker(line)
					ret.display = function(entry)
						local text = entry.text
						local icon, hl_group = " ", nil

						local start, _, kw = Highlight.match(text)
						if start then
							kw = Config.keywords[kw] or kw
							icon = Config.options.keywords[kw].icon or " "
							hl_group = "TodoFg" .. kw
							text = vim.trim(text:sub(start))
						end
						local filename = vim.fs.basename(entry.filename)
						return displayer({
							{ icon,     hl_group },
							{ text,     hl_group },
							{ filename, "Comment" },
						})
					end
					return ret
				end

				pickers.grep_string(opts)
			end

			vim.api.nvim_create_user_command("TodoTelescopeCustom", function()
				todo_custom({})
			end, {})
			vim.api.nvim_create_user_command("Todo", function()
				todo_custom({})
				vim.cmd("stopinsert")                    -- open the list in normal mode, for moving about with j/k
			end, { nargs = 0, desc = "Todo comments (Telescope)" })
			require("telescope").load_extension("todo-comments") -- forces it to load & cache

			local ext = require("telescope").extensions["todo-comments"]
			ext["todo"] = todo_custom
			ext["todo-comments"] = todo_custom
		end
	},
}
