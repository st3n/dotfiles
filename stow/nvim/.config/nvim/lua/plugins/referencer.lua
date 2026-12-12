return {
  "romus204/referencer.nvim",
  keys = {
    -- Key definition for ReferencerUpdate
    {
      "<leader>ru",
      -- The action string is the third element
      "<cmd>ReferencerUpdate<CR>",
      desc = "Update Referencer",
    },
    -- Key definition for ReferencerToggle
    {
      "<leader>rt",
      -- The action string is the third element
      "<cmd>ReferencerToggle<CR>",
      desc = "Toggle Referencer",
    },
  },
  config = function()
    require("referencer").setup({
      enable = false, -- noisy "N ref" on every function; <leader>rt toggles
      format = "  %d ref",
      show_no_reference = true,
      kinds = { 12, 6, 5, 23, 8 },
      hl_group = "Comment",
      color = "#FFA500",
      virt_text_pos = "eol",
      pattern = { "*.go", "*.py" },
      lsp_servers = { "gopls", "pyright" },
    })
  end,
}
