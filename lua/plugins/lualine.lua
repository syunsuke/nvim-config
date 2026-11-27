local function skkeleton_status()
  local ok, enabled = pcall(
    vim.fn["skkeleton#is_enabled"]
  )
  if not ok or not enabled then
    return ""
  end

  local mode_ok, mode = pcall(
    vim.fn["skkeleton#mode"]
  )
  if not mode_ok then
    return ""
  end

  local labels = {
    hira = "あ",
    kata = "ア",
    zenkaku = "Ａ",
    hankata = "半",
  }

  return labels[mode] or ""
end

local codecompanion_requests = {}

local function codecompanion_status()
  if next(codecompanion_requests) then
    return "CodeCompanion: 処理中"
  end
  return ""
end

local function file_path_parts()
  local name = vim.api.nvim_buf_get_name(0)
  if name == "" then
    return "", "[No Name]"
  end

  local root = vim.fs.root(0, { ".git" })
    or vim.fn.getcwd()
  root = vim.fs.normalize(root)

  local path = vim.fs.normalize(name)
  local prefix = root .. "/"
  if path:sub(1, #prefix) ~= prefix then
    return vim.fs.dirname(path) .. "/",
      vim.fs.basename(path)
  end

  local relative = path:sub(#prefix + 1)
  local dir = vim.fs.dirname(relative)
  local root_name = vim.fs.basename(root)
  if dir == "." then
    return root_name .. "/", vim.fs.basename(relative)
  end

  return root_name .. "/" .. dir .. "/",
    vim.fs.basename(relative)
end

local function git_file_path(bufnr)
  local name = vim.api.nvim_buf_get_name(bufnr)
  if name == "" then
    return nil
  end

  local root = vim.fs.root(bufnr, { ".git" })
  if not root then
    return nil
  end

  root = vim.fs.normalize(root)
  local path = vim.fs.normalize(name)
  local prefix = root .. "/"
  if path:sub(1, #prefix) ~= prefix then
    return nil
  end

  return root, path:sub(#prefix + 1)
end

local function update_git_diff(bufnr)
  local root, relative = git_file_path(bufnr)
  if not root then
    pcall(vim.api.nvim_buf_del_var, bufnr, "lualine_git_diff")
    return
  end

  vim.system({
    "git", "-C", root, "diff", "--numstat", "HEAD",
    "--", relative,
  }, { text = true }, function(result)
    local added, removed = 0, 0
    if result.code == 0 then
      local add, remove = result.stdout:match(
        "^(%d+)\t(%d+)\t"
      )
      added = tonumber(add) or 0
      removed = tonumber(remove) or 0
    end

    local modified = math.min(added, removed)
    local diff = {
      added = added - modified,
      modified = modified,
      removed = removed - modified,
    }

    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(bufnr) then
        return
      end
      vim.api.nvim_buf_set_var(
        bufnr, "lualine_git_diff", diff
      )
      local ok, lualine = pcall(require, "lualine")
      if ok then
        lualine.refresh()
      end
    end)
  end)
end

local function git_diff_source()
  local ok, diff = pcall(
    vim.api.nvim_buf_get_var,
    0,
    "lualine_git_diff"
  )
  return ok and diff or nil
end

local function setup_git_diff_refresh()
  local group = vim.api.nvim_create_augroup(
    "LualineGitDiff",
    { clear = true }
  )

  vim.api.nvim_create_autocmd({
    "BufEnter",
    "BufWritePost",
    "BufFilePost",
    "FocusGained",
  }, {
    group = group,
    callback = function(event)
      local bufnr = event.buf
      if bufnr == 0 then
        bufnr = vim.api.nvim_get_current_buf()
      end
      update_git_diff(bufnr)
    end,
  })

  local codecompanion_group =
    vim.api.nvim_create_augroup(
    "LualineCodeCompanion",
    { clear = true }
  )

  vim.api.nvim_create_autocmd("User", {
    group = codecompanion_group,
    pattern = {
      "CodeCompanionRequestStarted",
      "CodeCompanionRequestFinished",
    },
    callback = function(event)
      local request_id =
        (event.data or {}).id or "default"
      if event.match:sub(-7) == "Started" then
        codecompanion_requests[request_id] = true
      else
        codecompanion_requests[request_id] = nil
      end

      vim.schedule(function()
        local ok, lualine = pcall(
          require, "lualine"
        )
        if ok then
          lualine.refresh()
        end
      end)
    end,
  })
end

local function directory_path()
  local dir = file_path_parts()
  return dir
end

local function filename()
  local _, name = file_path_parts()
  return name
end

local function modified_color()
  local highlight = vim.api.nvim_get_hl(0, {
    name = "DiagnosticError",
  })
  if not highlight.fg then
    return "DiagnosticError"
  end

  return {
    fg = string.format("#%06x", highlight.fg),
    gui = "bold",
  }
end

return {
  {
    "nvim-lualine/lualine.nvim",
    init = setup_git_diff_refresh,
    dependencies = {
      { "nvim-tree/nvim-web-devicons", lazy = true },
      { "catppuccin/nvim" },
    },
    opts = {
      options = {
        theme = "auto",
        globalstatus = true,
      },
      sections = {
        lualine_a = {
          {
            "mode",
            fmt = function(mode)
              return mode:sub(1, 1)
            end,
          },
          skkeleton_status,
        },
        lualine_b = {},
        lualine_c = {
          { directory_path, color = "Comment" },
          {
            filename,
            color = function()
              if vim.bo.modified then
                return modified_color()
              end
              return "Normal"
            end,
          },
        },
        lualine_x = {
          codecompanion_status,
          "branch",
          {
            "diff",
            source = git_diff_source,
          },
        },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
    },
  },
}
