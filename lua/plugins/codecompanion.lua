return {
  "olimorris/codecompanion.nvim",
  -- version = "^18.0.0",
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  keys = {
    {
      "<leader>cc",
      "<cmd>CodeCompanionChat Toggle<cr>",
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
      desc = "Add selection to CodeCompanion chat",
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
