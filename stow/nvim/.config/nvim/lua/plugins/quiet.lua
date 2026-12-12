-- Noise reduction: keep the editor quiet by default.
return {
  -- Inline parameter/type hints (clangd, gopls, rust-analyzer) clutter every
  -- call. Off by default; toggle per session with <leader>uh.
  {
    "neovim/nvim-lspconfig",
    opts = { inlay_hints = { enabled = false } },
  },

  -- golangci-lint needs `go` to build its args; without it, it prints its
  -- help text and nvim-lint raises a "Parser failed" error toast on every
  -- Go buffer. Only run it when the Go toolchain exists.
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters = {
        golangcilint = {
          condition = function()
            return vim.fn.executable("go") == 1
          end,
        },
      },
    },
  },
}
