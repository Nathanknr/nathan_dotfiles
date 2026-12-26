--- Before you had to install lsp yourself and configure it.
--- Now mason will install it.
--- nvim lspconfig will configure that tedious config you had to do
--- mason-lspconfig will hook the mason install tothe nvim lsp config

return {
	{
		"mason-org/mason.nvim",
		opts = {},
	},
	{
		"neovim/nvim-lspconfig",
		config = function()
			vim.diagnostic.config({
				virtual_text = true,
			})
			vim.lsp.config("tinymist", {
				settings = {
					formatterMode = "typstyle",
					exportPdf = "onType", -- or "onSave"
					semanticTokens = "disable",
				},
			})
			vim.lsp.config("lastlint", {
				cmd = { "lastlint-lsp" },
				filetypes = { "tex", "plaintex" },
				root_markers = { ".git" },
			})
			vim.lsp.enable("lastlint")
		end,
	},
	{
		"mason-org/mason-lspconfig.nvim",
		opts = {
			ensure_installed = {
				"rust_analyzer",
				"pyright",
				"tinymist",
				"lua_ls",
			},
			automatic_enable = true,
		},
	},
}
