return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    cmd = "Neotree",
    opts = {
      filesystem = {
        filtered_items = {
          hide_dotfiles = false,
        },
      },
      window = {
        popup = {
          size = {
            width = "80%",
          },
        },
      },
    },
    keys = {
      {
        "<leader>ee",
        "<CMD>Neotree filesystem reveal "
          .. "position=float "
          .. "action=focus toggle<CR>",
        desc = "explore file",
      },
    },
    dependencies = {
      { "nvim-lua/plenary.nvim", lazy = true },
      {
        "nvim-tree/nvim-web-devicons",
        lazy = true,
      },
      { "MunifTanjim/nui.nvim", lazy = true },
    },
  },
}
