return {
  {
    "catppuccin/nvim",
    name = "catppuccin", -- This is the name Lazy uses for the plugin
    lazy = false,
    priority = 1000, -- Load early to set colorscheme before other plugins
    opts = {
      flavour = "frappe",
      auto_integrations = true,
    },
  },
}
