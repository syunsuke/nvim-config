return {
  -- Mason本体
  {
    "mason-org/mason.nvim",
    build = ":MasonUpdate",
    cmd = {
      "Mason",
      "MasonUpdate",
      "MasonLog",
      "MasonInstall",
      "MasonUninstall",
      "MasonUninstallAll",
    },
    config = true,
    opts = {
      ui = {
        border = "rounded",
        width = 0.8,
        height = 0.8,
      },
    },
  },

  -- Mason経由のLSP管理
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    opts = {
      ensure_installed = {
        "lua_ls",
        "clangd",
      },
      automatic_enable = true,
    },
    event = {
      "BufReadPre",
      "BufNewFile",
    },
    config = function(_, opts)
      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            diagnostics = {
              globals = { "vim", "conky" },
            },
          },
        },
      })

      require("mason").setup()
      require("mason-lspconfig").setup(opts)
    end,
  },

  -- LSP共通設定と個別サーバー
  {
    "neovim/nvim-lspconfig",
    event = {
      "BufReadPre",
      "BufNewFile",
    },
    dependencies = {
      "nvimdev/lspsaga.nvim",
    },
    config = function()
      local function common_on_attach(
        client,
        bufnr
      )
        vim.notify(
          ("LSP attached: %s (buf=%d)")
            :format(client.name, bufnr)
        )

        local function map(lhs, rhs, desc)
          vim.keymap.set("n", lhs, rhs, {
            buffer = bufnr,
            desc = desc,
          })
        end

        -- カーソル位置の説明を表示
        map(
          "K",
          "<cmd>Lspsaga hover_doc<CR>",
          "LSP: Hover Doc"
        )
        -- 変数名・関数名などを変更
        map(
          "<leader>rn",
          "<cmd>Lspsaga rename<CR>",
          "LSP: Rename"
        )
        -- 修正候補などのコードアクションを表示
        map(
          "ga",
          "<cmd>Lspsaga code_action<CR>",
          "LSP: Code Action"
        )
        -- 定義・参照などを一覧から探す
        map(
          "gr",
          "<cmd>Lspsaga finder<CR>",
          "LSP: Finder"
        )
        -- 定義をプレビュー表示
        map(
          "gd",
          "<cmd>Lspsaga peek_definition<CR>",
          "LSP: Peek Def"
        )
        -- 定義の場所へ移動
        map(
          "gD",
          "<cmd>Lspsaga goto_definition<CR>",
          "LSP: Go Def"
        )
        -- LSPサーバーを再起動
        map(
          "<leader>L",
          "<cmd>lsp restart<CR>",
          "LSP: Restart"
        )
      end

      vim.diagnostic.config({
        virtual_text = {
          spacing = 2,
          prefix = "●",
        },
        float = {
          border = "rounded",
          source = "if_many",
        },
        severity_sort = true,
      })

      -- 診断メッセージをフロート表示
      vim.keymap.set(
        "n",
        "<leader>d",
        vim.diagnostic.open_float,
        { desc = "diagnostic: float" }
      )

      vim.lsp.config("*", {
        on_attach = common_on_attach,
      })

      -- Ruff: 整形・lint・import整理
      vim.lsp.config("ruff", {
        cmd = { "ruff", "server" },
        settings = {},
        on_attach = function(client, bufnr)
          common_on_attach(client, bufnr)
          local caps = client.server_capabilities
          caps.hoverProvider = false

          -- Ruffで現在のPythonファイルを整形
          vim.keymap.set(
            "n", "<leader>F", function()
              vim.lsp.buf.format({
                async = false,
                filter = function(server)
                  return server.name == "ruff"
                end,
              })
            end, {
              buffer = bufnr,
              desc = "Ruff: Format",
            }
          )
        end,
      })

      -- BasedPyright: 型チェック・補完
      vim.lsp.config("basedpyright", {
        cmd = {
          "basedpyright-langserver",
          "--stdio",
        },
        settings = {
          basedpyright = {
            disableOrganizeImports = true,
            analysis = {
              typeCheckingMode = "basic",
              diagnosticMode = "workspace",
            },
          },
        },
      })

      -- Haskell Language Server
      vim.lsp.config("hls", {
        cmd = {
          "haskell-language-server-wrapper",
          "--lsp",
        },
        settings = {
          haskell = {
            formattingProvider = "ormolu",
          },
        },
      })

      vim.lsp.enable("ruff")
      vim.lsp.enable("basedpyright")
      vim.lsp.enable("hls")
    end,
  },

  -- Lspsaga UI
  {
    "nvimdev/lspsaga.nvim",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons",
    },
    enabled = true,
    config = function()
      require("lspsaga").setup({})
    end,
  },
}
