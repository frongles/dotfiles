-- ===================================
--  Vim Plugins
-- ===================================

-- ===================================
--  Plugin Manager (lazy.nvim)
-- ===================================
-- Auto-install lazy.nvim if not installed
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable",
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

-- ===================================
--  Plugins
-- ===================================
require("lazy").setup({
	{
		"miikanissi/modus-themes.nvim",
		priority = 1000,
		config = function()
			require("modus-themes").setup({
				style = "auto",
				variants = "tinted",
				transparent = false,
				dim_inactive = true,
				line_nr_column_background = true,
				sign_column_background = true,
				-- Value is any valid attr-list value for `:help nvim_set_hl`
				styles = {
					comments = { italic = true },
					keywords = { italic = true },
					functions = {},
					variables = {},
				},
			})

			vim.cmd.colorscheme("modus")
		end,
	},
	-- UI
	{
		"nvim-lualine/lualine.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			require("lualine").setup({
				--options = { theme = "gruvbox" },
			})
		end,
	},

	-- File explorer
	{
		"nvim-tree/nvim-tree.lua",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			require("nvim-tree").setup({})
		end,
	},

	-- pane navigation
	{
		"christoomey/vim-tmux-navigator",
		init = function()
			vim.g.tmux_navigator_no_mappings = 1
		end,
	},

	-- Surround
	{
		"kylechui/nvim-surround",
		version = "^3.0.0", -- Use for stability; omit to use `main` branch for the latest features
		event = "VeryLazy",
		config = function()
			require("nvim-surround").setup({})
		end,
	},

	-- Git signs in the gutter
	{
		"lewis6991/gitsigns.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = {
			signs = {
				add = { text = "+" },
				change = { text = "~" },
				delete = { text = "_" },
				topdelete = { text = "‾" },
				changedelete = { text = "~" },
			},
			current_line_blame = true,
			current_line_blame_opts = {
				virt_text = true,
				virt_text_pos = "eol",
				delay = 300,
				ignore_whitespace = false,
			},

			preview_config = {
				border = "single",
			},

			on_attach = function(bufnr)
				local gs = package.loaded.gitsigns

				local function map(mode, l, r, desc)
					vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
				end

				-- match your style: <leader> prefix
				map("n", "<leader>gp", gs.preview_hunk, "Git preview hunk")
				map("n", "<leader>gb", gs.toggle_current_line_blame, "Git toggle line blame")
				map("n", "<leader>gd", gs.toggle_deleted, "Git toggle deleted (inline old lines)")
				map("n", "<leader>gs", gs.stage_hunk, "Git stage hunk")
				map("n", "<leader>gr", gs.reset_hunk, "Git reset hunk")
				map("v", "<leader>gs", function()
					gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
				end, "Git stage selection")
				map("v", "<leader>gr", function()
					gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
				end, "Git reset selection")

				-- navigation (like Xcode next/prev change)
				map("n", "]c", function()
					if vim.wo.diff then
						return "]c"
					end
					vim.schedule(function()
						gs.next_hunk()
					end)
					return "<Ignore>"
				end, "Next git hunk")
				map("n", "[c", function()
					if vim.wo.diff then
						return "[c"
					end
					vim.schedule(function()
						gs.prev_hunk()
					end)
					return "<Ignore>"
				end, "Prev git hunk")
			end,
		},
	},

	{
		-- tree sitter
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		build = ":TSUpdate",
		config = function()
			require("nvim-treesitter").install({
				"sql",
				"bash",
				"lua",
				"python",
				"javascript",
				"rust",
				"typescript",
				"markdown",
				"toml",
				"wgsl",
				"kotlin",
				"yaml",
				"terraform",
				"hcl",
				"dockerfile",
				"json",
				"html",
				"css",
				"ini",
				"gitignore",
				"gitcommit",
				"git_config",
				"git_rebase",
				"diff",
			})
		end,
	},

	{
		"nvim-treesitter/nvim-treesitter-context",
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		config = function()
			require("treesitter-context").setup({
				enable = true,
				max_lines = 3, -- how many context lines to show
				trim_scope = "outer", -- drop inner contexts first
				mode = "cursor", -- follow cursor (recommended)
				separator = "─",
			})
		end,
	},

	-- Telescope + deps
	{
		"nvim-telescope/telescope.nvim",
		branch = "master",
		dependencies = { "nvim-lua/plenary.nvim" },
		config = function()
			local telescope = require("telescope")
			telescope.setup({
				defaults = {
					sorting_strategy = "ascending",
					layout_config = { prompt_position = "top" },
				},
				pickers = {
					find_files = {
						find_command = {
							"fd",
							"--type",
							"f",
							"--strip-cwd-prefix",
							"--exclude",
							".git",
							"--exclude",
							"node_modules",
							"--exclude",
							"Library",
							"--exclude",
							"go",
							"--exclude",
							"venv",
							"--exclude",
							"Pictures",
							"--exclude",
							"Downloads",
							"--exclude",
							"ICare/HelpManual",
							"--exclude",
							"ICare/User Interface",
							"--exclude",
							"XacomPagerServer/client",
							"--exclude",
							"XacomPagerServer/fileServe",
						},
					},
				},
			})

			-- load native sorter (if installed)
			pcall(telescope.load_extension, "fzf")
		end,
	},

	-- Native sorter for speed (requires make)
	{
		"nvim-telescope/telescope-fzf-native.nvim",
		build = "make",
	},
	-- formatting engine
	{
		"stevearc/conform.nvim",
		config = function()
			require("conform").setup({
				formatters_by_ft = {
					lua = { "stylua" },
					rust = { "rustfmt" },
					typescript = { "prettierd", "prettier", stop_after_first = true },
					typescriptreact = { "prettierd", "prettier", stop_after_first = true },
					javascript = { "prettierd", "prettier", stop_after_first = true },
					javascriptreact = { "prettierd", "prettier", stop_after_first = true },
					--typescript = { "prettierd" },
					sh = { "shfmt" },
					bash = { "shfmt" },
				},
			})
		end,
	},

	-- linting engine
	{
		"mfussenegger/nvim-lint",
		config = function()
			local lint = require("lint")
			lint.linters_by_ft = {
				-- tflint runs as an LSP via mason-lspconfig
				dockerfile = { "hadolint" },
			}

			vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "InsertLeave" }, {
				group = vim.api.nvim_create_augroup("user-lint", { clear = true }),
				callback = function(ev)
					lint.try_lint()
					-- actionlint only understands GitHub workflow files
					if vim.api.nvim_buf_get_name(ev.buf):match("/%.github/workflows/") then
						lint.try_lint("actionlint")
					end
				end,
			})
		end,
	},

	{
		"AlexandrosAlexiou/kotlin.nvim",
		ft = { "kotlin" },

		dependencies = {
			"mason-org/mason.nvim",
			"mason-org/mason-lspconfig.nvim",

			"stevearc/oil.nvim",
			"folke/trouble.nvim",
		},

		config = function()
			require("kotlin").setup({
				root_markers = {
					"settings.gradle.kts",
					"settings.gradle",
					"build.gradle.kts",
					"build.gradle",
					"gradlew",
					".git",
				},

				build_tool = "gradle",

				-- The Kotlin server is IntelliJ-based and relatively heavy.
				jvm_args = {
					"-Xmx4g",
				},
			})
		end,
	},

	{
		"inkarkat/vim-ReplaceWithRegister",
		branch = "stable",
		lazy = false,

		init = function()
			-- Neovim 0.11+ defines these as built-in LSP mappings.
			-- They prevent `griw` and `gra...` from reaching the plugin.
			pcall(vim.keymap.del, "n", "gri")
			pcall(vim.keymap.del, "n", "gra")
			pcall(vim.keymap.del, "x", "gra")
		end,
		--[[
        --  griw      replace the current wort
        --  grr       replace the current line
        --  gr$       replace from cursor to end of line
        --  grip      replace the inside of a paragraph
        --  grap      replace around a paragraph
        --  3grr      replace three lines
        --]]
	},

	-- mason tool installer
	{
		"WhoIsSethDaniel/mason-tool-installer.nvim",
	},

	-- ===================================
	-- LSP & Completion
	-- ===================================
	{ "neovim/nvim-lspconfig" }, -- LSP configs
	{ "williamboman/mason.nvim" }, -- LSP installer
	{ "williamboman/mason-lspconfig.nvim" }, -- bridge Mason + lspconfig
	{ "hrsh7th/nvim-cmp" }, -- completion engine
	{ "hrsh7th/cmp-nvim-lsp" }, -- LSP source for cmp
	{ "L3MON4D3/LuaSnip" }, -- snippet engine
	{ "saadparwaiz1/cmp_luasnip" }, -- snippet completions
	--{ "github/copilot.vim" },
})
