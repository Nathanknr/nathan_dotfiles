--- Formatter are these external program that dont interact well with nvim
--- Conform acts as a bridge between our buffer and these external formatters
local prettier = { "prettierd", "prettier", stop_after_first = true }
return {
  "stevearc/conform.nvim",
  event = { "BufWritePre" },
  cmd = { "ConformInfo" },
  opts = {
    format_on_save = { timeout_ms = 500, lsp_format = "fallback" },
    formatters_by_ft = {
      python = { "ruff_organize_imports", "ruff_format" },
      html = prettier,
      css = prettier,
      javascript = prettier,
      json = prettier,
      markdown = prettier,
    },
  },
}
