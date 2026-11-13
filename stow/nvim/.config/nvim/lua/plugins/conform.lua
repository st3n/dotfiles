return {
  "stevearc/conform.nvim",
  opts = {
    formatters_by_ft = {
      yaml = { "yamlfmt" },
      -- Add bitbake here
      bitbake = { "bitbake_format" },
    },
    formatters = {
      yamlfmt = {
        command = "yamlfmt",
        args = { "-formatter", "basic", "-indentless_arrays=true" },
      },
      -- Define the bitbake-format command
      bitbake_format = {
        command = "bitbake-format",
        -- Optional: add specific arguments if you have a config file
        -- args = { "--color", "never" },
      },
    },
  },
}
