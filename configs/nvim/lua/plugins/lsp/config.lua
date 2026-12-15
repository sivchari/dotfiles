local M = {}

M.setup = function()
	-- Advertise blink.cmp's completion capabilities (snippets etc.) to every server.
	vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })

	local lsps = {
		"gopls",
		"rust_analyzer",
		"ts_ls",
		"lua_ls",
	}
	for _, lsp in ipairs(lsps) do
		vim.lsp.config[lsp] = require("plugins.lsp." .. lsp)
		vim.lsp.enable(lsp)
	end

	-- Shared by every server: inlay hints, and for rust-analyzer, format on save.
	local format_group = vim.api.nvim_create_augroup("lsp_format_on_save", { clear = true })
	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("lsp_attach", { clear = true }),
		callback = function(args)
			local client = vim.lsp.get_client_by_id(args.data.client_id)
			if not client then
				return
			end
			if client:supports_method("textDocument/inlayHint") then
				vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
			end
			if client.name == "rust_analyzer" and client:supports_method("textDocument/formatting") then
				vim.api.nvim_clear_autocmds({ group = format_group, buffer = args.buf })
				vim.api.nvim_create_autocmd("BufWritePre", {
					group = format_group,
					buffer = args.buf,
					-- Synchronous: an async format would land after the write.
					callback = function()
						vim.lsp.buf.format({ bufnr = args.buf, id = client.id })
					end,
				})
			end
		end,
	})
end

return M
