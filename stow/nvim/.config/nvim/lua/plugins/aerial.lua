return {
  "stevearc/aerial.nvim",
  event = "VeryLazy",
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-tree/nvim-web-devicons",
  },
  opts = {
    attach_mode = "global",
    backends = { "lsp", "treesitter", "markdown", "man" },
    layout = {
      max_width = { 40, 0.3 },
      width = 35,
      min_width = 30,
      default_direction = "prefer_right",
      placement = "edge",
    },
    show_guides = true,
    guides = {
      mid_item = "├ ",
      last_item = "└ ",
      nested_top = "│ ",
      whitespace = "  ",
    },
    filter_kind = false, -- show everything in Go (init(), vars, constants...)

    highlight_on_hover = true,
    nerd_font = "auto",

    -- Keymaps inside the aerial buffer
    on_attach = function(bufnr)
      vim.keymap.set("n", "<leader>o", "<cmd>AerialToggle!<CR>", { buffer = bufnr, desc = "Toggle outline" })
      vim.keymap.set("n", "{", "<cmd>AerialPrev<CR>", { buffer = bufnr })
      vim.keymap.set("n", "}", "<cmd>AerialNext<CR>", { buffer = bufnr })
    end,
  },

  -- NEW 2025 way: proper autocmd that works with current aerial versions
  config = function(_, opts)
    local aerial = require("aerial")

    aerial.setup(opts)

    -- Auto-collapse noisy testify suites and long field lists in Go files
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "go",
      callback = function()
        -- Wait until aerial has processed the buffer
        vim.schedule(function()
          if not aerial.is_open() then
            return
          end

          -- Collapse everything first
          aerial.collapse_all()

          -- Now selectively expand the symbols we actually care about:
          --   • init() functions
          --   • exported functions/methods (start with uppercase letter)
          --   • TestMain
          aerial.nav_each(function(node)
            if node.kind == "Function" then
              local name = node.name or ""
              if name == "init" or name == "TestMain" or name:match("^[A-Z]") then
                aerial.nav_select(node, { expand = true })
              end
            end
          end)
        end)
      end,
    })
  end,
}
