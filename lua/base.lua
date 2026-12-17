require("remaps")              -- move around basic vim keybindings to new keys
require("keybindings")         -- add in new keybindings
require("functions/localopen") -- open files relative to the current file
require("functions/safeedit")  -- opens a buffer after moving to a non-terminal window
require("functions/definesource")
require("functions/moveline")
require("functions/clearbuffers")
require("functions/treesitter")
-- env sourcing
-- ~/Tools (jfglatex, jvim, cortex, ...) is only put on PATH by fish's config, so a Neovide started any other way (the
-- desktop launcher, opening a file from the file manager) couldn't find them: texlab's jfglatex builds failed.
-- Skipped when it's already there (started from fish), so PATH doesn't collect duplicates
local tools = vim.fn.expand("~/Tools")
if not vim.tbl_contains(vim.split(vim.env.PATH, ":", { plain = true }), tools) then
	vim.env.PATH = tools .. ":" .. vim.env.PATH
end
vim.env.VIRTUAL_ENV = vim.fn.expand("~/pysphere")
vim.env.PATH = vim.env.VIRTUAL_ENV .. "/bin:" .. vim.env.PATH


-- standard stuff
vim.opt.ignorecase = false
vim.opt.clipboard = "unnamedplus"
vim.opt.relativenumber = true
vim.opt.number = true --so that the current line is numbered
vim.o.winborder = "rounded"

-- Change the command line to hide it
vim.opt.cmdheight = 0
vim.opt.showmode = false
vim.opt.shortmess:append("aFcIO")

-- Enable autoread and set up checking triggers
vim.o.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
	command = "if mode() != 'c' | checktime | endif",
	pattern = "*",
})

--font and appearance
vim.o.guifont = "CaskaydiaCove NFM:h11"
vim.opt.guicursor = "n-v-c:block,i-ci-ve:ver25,r-cr:hor20,o:hor50,t:ver25-TermCursor"
vim.opt.expandtab = false
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4


-- wrapping
vim.opt.wrap = true
vim.opt.breakindent = true
vim.opt.linebreak = true

-- spelling
-- the jvim repo itself (~/.config/nvim only symlinks init.lua and lua/ into it), so the word list is version-controlled
vim.g.jvim_root = vim.fn.fnamemodify(vim.uv.fs_realpath(vim.fn.stdpath("config") .. "/lua"), ":h")
vim.opt.spelllang = "en_gb"
vim.opt.spelloptions:append("camel")                         -- check camelCase/CamelCase words part by part
vim.opt.spellfile = vim.g.jvim_root .. "/spell/en.utf-8.add" -- zg adds words here, zw marks them wrong
vim.api.nvim_create_autocmd("FileType", {
	desc = "Spellcheck prose filetypes (treesitter limits it to text/comments, not commands or maths)",
	pattern = { "tex", "plaintex", "rst", "markdown", "text", "gitcommit", "cortex" },
	callback = function() vim.opt_local.spell = true end,
})

-- softer autocomplete
vim.opt.wildmenu = true
vim.opt.wildmode = "longest:full,full"

-- folding

vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevel = 99 -- Keeps files open by default
vim.api.nvim_set_hl(0, "Folded", { bg = "NONE" })
vim.opt.foldtext = ""

-- Highlight text on yank (copy)
vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Briefly highlight yanked text",
	group = vim.api.nvim_create_augroup("clear_highlight_yank", { clear = true }),
	callback = function()
		vim.hl.hl_op({
			higroup = "IncSearch",
			timeout = 150, -- ms duration
		})
	end,
})
