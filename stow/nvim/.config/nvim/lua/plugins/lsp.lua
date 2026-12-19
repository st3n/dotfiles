return {
  -- add symbols-outline
  {
    "simrat39/symbols-outline.nvim",
    cmd = "SymbolsOutline",
    keys = { { "<leader>cs", "<cmd>SymbolsOutline<cr>", desc = "Symbols Outline" } },
    opts = {
      -- add your options that should be passed to the setup() function here
      position = "right",
    },
  },

  {
    "neovim/nvim-lspconfig",
    config = function()
      local lspconfig = require("lspconfig")
      lspconfig.gopls.setup({
        cmd = { "gopls" },
      })
      -- Arduino LSP setup with dynamic fqbn
      lspconfig.arduino_language_server.setup({
        filetypes = { "arduino" },
        on_new_config = function(new_config, new_root_dir)
          local config_path = new_root_dir .. "/.arduino_config.lua"
          local fqbn = "arduino:avr:mega" -- Default fallback
          if vim.fn.filereadable(config_path) == 1 then
            local config = dofile(config_path)
            fqbn = config.board or fqbn
          end
          new_config.cmd = {
            "arduino-language-server",
            "-fqbn",
            fqbn,
          }
        end,
        root_dir = lspconfig.util.root_pattern(".arduino_config.lua", "*.ino", ".git"),
        on_attach = function(client, bufnr)
          -- Bind default LazyVim-style keys (copy from opts.servers["*"].keys)
          local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
          end
          map("n", "gd", vim.lsp.buf.definition, "Goto Definition")
          map("n", "gr", vim.lsp.buf.references, "References")
          map("n", "gI", vim.lsp.buf.implementation, "Goto Implementation")
          map("n", "gy", vim.lsp.buf.type_definition, "Goto T[y]pe Definition")
          map("n", "gD", vim.lsp.buf.declaration, "Goto Declaration")
          map("n", "K", vim.lsp.buf.hover, "Hover")
          map("n", "gK", vim.lsp.buf.signature_help, "Signature Help")
          map("i", "<c-k>", vim.lsp.buf.signature_help, "Signature Help")
          map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code Action")
          map("n", "<leader>cr", vim.lsp.buf.rename, "Rename")
          -- Add more from LazyVim defaults if needed
        end,
      })

      lspconfig.clangd.setup({
        filetypes = { "c", "cpp" }, -- Overlap on arduino for .ino if needed
        cmd = { "clangd", "--background-index" }, -- Standard clangd flags
        init_options = {
          fallbackFlags = { "-std=c++11" }, -- Optional: Adjust for Arduino C++
        },
        on_attach = function(client, bufnr)
          -- Clangd-specific keys (e.g., switch header)
          vim.keymap.set(
            "n",
            "<leader>sh",
            "<cmd>ClangdSwitchSourceHeader<cr>",
            { buffer = bufnr, desc = "Switch Source/Header (Clangd)" }
          )
        end,
      })
    end,
    opts = {
      autoformat = false,
      servers = {
        clangd = {
          keys = {
            { "<leader>ch", "<cmd>LspClangdSwitchSourceHeader<cr>", desc = "Switch Source/Header (C/C++)" },
          },
        },
      },
    },
  },
}
