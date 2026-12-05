-- Rust: the lazyvim.plugins.extras.lang.rust extra (see lazyvim.json) provides
-- treesitter (rust, ron, toml), rustaceanvim (rust-analyzer), crates.nvim and codelldb.
return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      vim.list_extend(opts.ensure_installed, { "rust", "ron", "toml" })
    end,
  },
  {
    "mrcjkb/rustaceanvim",
    opts = {
      server = {
        default_settings = {
          ["rust-analyzer"] = {
            cargo = { allFeatures = true, loadOutDirsFromCheck = true, buildScripts = { enable = true } },
            procMacro = { enable = true },
            check = { command = "clippy" },
            inlayHints = { lifetimeElisionHints = { enable = "skip_trivial" } },
          },
        },
      },
    },
  },
  {
    -- aerial outline: rust-analyzer symbols (LSP) with treesitter fallback
    "stevearc/aerial.nvim",
    opts = function(_, opts)
      opts.filter_kind = opts.filter_kind or false
    end,
  },
}
