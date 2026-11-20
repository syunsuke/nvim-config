return {
  "olimorris/codecompanion.nvim",
  version = "^18.0.0",
  dependencies = {
    "nvim-lua/plenary.nvim",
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
