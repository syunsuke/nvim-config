return {
  {
    "marcussimonsen/let-it-snow.nvim",
    cmd = "LetItSnow",
    opts = {
      delay = 200,
    },
  },

  {
    "xiyaowong/transparent.nvim",
    config = function()
      vim.cmd[[TransparentEnable]]
    end,
  },

  {
    "catppuccin/nvim",
    enabled = true,
    name = "catppuccin",
    config = function()
      require("catppuccin").setup({
        flavour = "mocha",
        -- flavour = "latte",
        transparent_background = vim.g.transparent_background,
      })
    end,
  },

  {
    "rebelot/kanagawa.nvim",
    priority = 1000,
    config = function()
      require("kanagawa").setup({
        theme = "wave",
      })
      vim.cmd.colorscheme "kanagawa"
    end,
  },
}
