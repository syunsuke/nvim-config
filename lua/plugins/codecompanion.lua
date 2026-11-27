return {
  "olimorris/codecompanion.nvim",
  -- version = "^18.0.0",
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  keys = {
    {
      "<leader>cc",
      function()
        local narrow = vim.o.columns < 120
        require("codecompanion").toggle_chat({
          window_opts = {
            layout = narrow and "horizontal"
              or "vertical",
            position = narrow and "bottom"
              or "left",
            width = 0.5,
            height = 0.5,
          },
        })
      end,
      desc = "Toggle CodeCompanion chat",
    },
    {
      "<leader>ca",
      "<cmd>CodeCompanionActions<cr>",
      mode = { "n", "v" },
      desc = "Open CodeCompanion actions",
    },
    {
      "<leader>cs",
      "<cmd>CodeCompanionChat Add<cr>",
      mode = "v",
      desc = "Add selection to "
        .. "CodeCompanion chat",
    },
  },
  opts = {
    adapters = {
      acp = {
        codex = function()
          return require(
            "codecompanion.adapters"
          ).extend("codex", {
            defaults = {
              auth_method = "chat-gpt",
            },
          })
        end,
      },
    },
    interactions = {
      chat = {
        adapter = "codex",
      },
    },
  },
}
