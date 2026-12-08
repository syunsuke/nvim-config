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
    display = {
      chat = {
        title = {
          position = "winbar",
          text = {
            winbar = function(metadata)
              local project = vim.fs.basename(
                vim.fn.getcwd()
              ) or vim.fn.getcwd()
              project = project:gsub("%%", "%%%%")

              local adapter = metadata.adapter
              local model = adapter.model
              local name = adapter.name
              if model then
                name = name .. " · " .. model
              end
              return string.format(
                "%%#CodeCompanionChatHeader# "
                  .. "%s%%*%%=%%#Comment#%s ",
                project,
                name
              )
            end,
          },
        },
      },
    },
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
        keymaps = {
          paste_clipboard = {
            modes = { n = "<leader>cp" },
            callback = function(chat)
              if chat.current_request
                or chat._turn_in_progress
              then
                vim.notify(
                  "CodeCompanion is responding",
                  vim.log.levels.INFO
                )
                return
              end

              local content = vim.fn.getreg("+")
              if content == "" then
                return
              end

              local input = chat.prompt.input
              local bufnr = input and input.bufnr
                or chat.bufnr

              if input then
                local prompt = input:get_prompt()
                input:add_prompt(
                  (prompt ~= "" and "\n" or "")
                    .. content
                )
                input:focus()
              else
                local start_row = chat.header_line + 1
                local prompt = vim.api.nvim_buf_get_lines(
                  bufnr, start_row, -1, false
                )

                while #prompt > 0
                  and prompt[#prompt] == ""
                do
                  table.remove(prompt)
                end

                if #prompt == 0 then
                  prompt = {}
                end
                vim.list_extend(
                  prompt,
                  vim.split(content, "\n", {
                    plain = true,
                    trimempty = false,
                  })
                )

                chat.prompt:make_editable()
                vim.api.nvim_buf_set_lines(
                  bufnr, start_row, -1, false, prompt
                )
              end

              vim.cmd("stopinsert")
              local line = vim.api.nvim_buf_line_count(bufnr)
              local text = vim.api.nvim_buf_get_lines(
                bufnr, line - 1, line, false
              )[1] or ""
              local win = input and input.winnr
                or vim.api.nvim_get_current_win()
              vim.api.nvim_win_set_cursor(
                win, { line, math.max(0, #text - 1) }
              )
            end,
            description = "Append system clipboard",
          },
          copy_last_response = {
            modes = { n = "<leader>cy" },
            callback = function(chat)
              if chat.current_request
                or chat._turn_in_progress
              then
                vim.notify(
                  "CodeCompanion is responding",
                  vim.log.levels.INFO
                )
                return
              end

              local lines = vim.api.nvim_buf_get_lines(
                chat.bufnr, 0, -1, false
              )
              local llm_role = chat.ui.roles.llm
              if type(llm_role) == "function" then
                llm_role = llm_role(chat.adapter)
              end
              local llm_header = chat.ui:format_header(
                llm_role
              )
              local user_header = chat.ui:format_header(
                chat.ui.roles.user
              )
              local start_row

              for row = #lines, 1, -1 do
                if lines[row] == llm_header then
                  start_row = row
                  break
                end
              end

              if not start_row then
                vim.notify(
                  "No AI response to copy",
                  vim.log.levels.INFO
                )
                return
              end

              local end_row = #lines
              for row = start_row + 1, #lines do
                if lines[row] == user_header then
                  end_row = row - 1
                  break
                end
              end

              local response = {}
              for row = start_row, end_row do
                table.insert(response, lines[row])
              end
              if #response < 2
                or vim.trim(table.concat(response, "\n"))
                  == vim.trim(llm_header)
              then
                vim.notify(
                  "No AI response to copy",
                  vim.log.levels.INFO
                )
                return
              end

              vim.fn.setreg("+", response, "l")
              vim.notify(
                "AI response copied",
                vim.log.levels.INFO
              )
            end,
            description = "Copy last AI response",
          },
        },
      },
    },
  },
}
