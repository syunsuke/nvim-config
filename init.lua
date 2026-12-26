if vim.fn.has("wsl") == 1 then
  vim.g.clipboard = {
    name = "WslClipboard",
    copy = {
      ["+"] = "clip.exe",
      ["*"] = "clip.exe",
    },
    paste = {
      ["+"] = [[powershell.exe -NoLogo -NoProfile -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))]],
      ["*"] = [[powershell.exe -NoLogo -NoProfile -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))]],
    },
    cache_enabled = 0,
  }
end

require("config.lazy")

----------------------------------------------------
--- opt
----------------------------------------------------

vim.opt.number = true
vim.opt.relativenumber = true

vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.smarttab = true

vim.opt.clipboard = "unnamedplus"

----------------------------------------------------
--- keymap
----------------------------------------------------

vim.keymap.set("i", "jj", "<Esc>")
vim.keymap.set("n", "<leader>rr", "<Cmd>Jaq<CR>")

-- vim.keymap.set(
--   "n", "<space>k",
--   vim.diagnostic.open_float
-- )
-- vim.keymap.set(
--   "n", "K", "<cmd>Lspsaga hover_doc<CR>"
-- )
-- vim.keymap.set(
--   "t", "<Esc><Esc>", "<C-\\><C-n>"
-- )

----------------------------------------------------
--- Pi: selected code explanation
----------------------------------------------------

local pi_request_id = 0

local function show_pi_result(output)
  local buf = vim.api.nvim_create_buf(false, true)
  local lines = vim.split(output, "\n", {
    plain = true,
  })

  vim.api.nvim_buf_set_lines(
    buf, 0, -1, false, lines
  )
  vim.bo[buf].filetype = "markdown"
  vim.bo[buf].modifiable = false

  local width = math.max(
    20, math.min(76, vim.o.columns - 4)
  )
  local height = math.max(
    5, math.min(22, vim.o.lines - 6)
  )

  local win = vim.api.nvim_open_win(
    buf,
    true,
    {
      relative = "editor",
      width = width,
      height = height,
      row = math.max(
        0, math.floor((vim.o.lines - height) / 2)
      ),
      col = math.max(
        0, math.floor((vim.o.columns - width) / 2)
      ),
      style = "minimal",
      border = "rounded",
      title = "Pi - Explanation",
    }
  )

  vim.wo[win].wrap = true
  vim.wo[win].linebreak = true
  vim.wo[win].conceallevel = 2
  vim.wo[win].number = false
  vim.wo[win].relativenumber = false

  vim.keymap.set(
    "n", "q", "<Cmd>close<CR>",
    { buffer = buf, silent = true }
  )
end

local function explain_with_pi()
  local first = vim.fn.getpos("v")[2]
  local last = vim.fn.getpos(".")[2]
  local source_buf = vim.api.nvim_get_current_buf()

  if first > last then
    first, last = last, first
  end

  local lines = vim.api.nvim_buf_get_lines(
    source_buf, first - 1, last, false
  )
  local code = table.concat(lines, "\n")

  vim.api.nvim_feedkeys(
    vim.api.nvim_replace_termcodes(
      "<Esc>", true, false, true
    ),
    "n",
    false
  )

  pi_request_id = pi_request_id + 1
  local this_request = pi_request_id

  local prompt =
    "次のコードを日本語で簡潔に解説して。\n"
    .. "Markdownの表は使わないでください。\n"
    .. "コードは変更しないでください。\n\n"
    .. "```\n" .. code .. "\n```"

  local function run_pi(model, label)
    if this_request ~= pi_request_id then
      return
    end

    vim.notify("Pi: " .. label .. " で解説中...")
    vim.system(
      {
        "pi", "-p", "--no-session",
        "--tools", "", "--model", model,
        prompt,
      },
      { text = true },
      function(result)
        vim.schedule(function()
          if this_request ~= pi_request_id then
            return
          end
          if result.code ~= 0 then
            vim.notify(
              result.stderr or "Pi error",
              vim.log.levels.ERROR
            )
            return
          end
          show_pi_result(result.stdout or "")
        end)
      end
    )
  end

  -- Check the Windows Ollama server first.
  -- Fall back to Linux Ollama if unreachable.
  vim.system(
    {
      "curl", "-fsS", "--connect-timeout", "1",
      "--max-time", "2",
      "http://sycom-i7:11434/api/tags",
    },
    { text = true },
    function(result)
      vim.schedule(function()
        if this_request ~= pi_request_id then
          return
        end
        if result.code == 0 then
          run_pi("ollama/qwen3.5:9b", "Windows")
        else
          run_pi(
            "ollama-local/qwen2.5-coder:3b",
            "Linux"
          )
        end
      end)
    end
  )
end

vim.keymap.set(
  "x", "<leader>ae", explain_with_pi,
  { desc = "Explain selected code with Pi" }
)
