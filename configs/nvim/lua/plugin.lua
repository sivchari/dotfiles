return {
	{
		"nvim-tree/nvim-tree.lua",
		event = "VimEnter",
		config = function()
			require("plugins.tree").setup()
		end,
	},
	{
		"kdheepak/lazygit.nvim",
		event = "VeryLazy",
	},
	{ "mattn/vim-goimports" },
	{
		"nacro90/numb.nvim",
		config = function()
			require("plugins.numb").setup()
		end,
	},
	{
		"folke/flash.nvim",
		event = "VeryLazy",
	},
	{
		"nvim-telescope/telescope.nvim",
		event = { "BufReadPre", "BufNewFile" },
	},
	{
		"zbirenbaum/copilot.lua",
		event = "VeryLazy",
		config = function()
			require("copilot").setup({
				suggestion = {
					auto_trigger = true,
					accept = false,
				},
			})
		end,
	},
	{
		"nvim-lua/plenary.nvim",
		event = "VeryLazy",
	},
	{
		"saghen/blink.cmp",
		-- Release tags ship a prebuilt fuzzy matcher; main would need a Rust build.
		version = "1.*",
		event = { "InsertEnter", "CmdlineEnter" },
		config = function()
			require("plugins.cmp").setup()
		end,
	},
	{
		"neovim/nvim-lspconfig",
		config = function()
			require("plugins.lsp.config").setup()
		end,
		event = "VeryLazy",
	},
	{
		"sivchari/claude-code",
		config = function()
			require("claude-code").setup()
		end,
		event = "VeryLazy",
	},
	{
        "sago35/tinygo.vim",
		event = "VeryLazy",
	},
	{
		"sindrets/diffview.nvim",
		cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
	},
}
