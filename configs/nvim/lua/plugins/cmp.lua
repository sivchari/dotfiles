local M = {}

M.setup = function()
	require("blink.cmp").setup({
		-- Same keys as the former nvim-cmp setup. <Tab> is left to copilot.lua.
		keymap = {
			preset = "none",
			["<C-a>"] = { "select_prev", "fallback" },
			["<C-s>"] = { "select_next", "fallback" },
			["<C-p>"] = { "select_prev", "fallback" },
			["<C-n>"] = { "select_next", "fallback" },
			["<C-q>"] = { "show", "fallback" },
			["<C-w>"] = { "hide", "fallback" },
			["<C-e>"] = { "hide", "fallback" },
			["<C-d>"] = { "select_and_accept", "fallback" },
			["<C-y>"] = { "select_and_accept", "fallback" },
		},
		sources = {
			default = { "lsp", "snippets", "buffer", "path" },
		},
		cmdline = {
			keymap = { preset = "cmdline" },
			completion = { menu = { auto_show = true } },
		},
	})
end

return M
