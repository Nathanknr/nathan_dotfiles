--- mason-lsp config just only ensure istnallation of lsp server
--- for other tools one must use the tool installer
return {
	"WhoIsSethDaniel/mason-tool-installer.nvim",
	dependencies = { "mason-org/mason.nvim" },
	opts = { ensure_installed = { "djlint", "prettier" } },
}
