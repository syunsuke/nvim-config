local banner = vim.fn.stdpath("config")
  .. "/assets/banner.png"
local banner_mark = "__SNACKS_DASHBOARD_BANNER__"
local banner_placement

local function dashboard_width(screen_width)
  return math.max(1, math.min(64, screen_width - 4))
end

local function banner_width(width)
  return math.min(40, width - 8)
end

local function can_show_banner(width, height)
  if width < 52 or height < 25 then
    return false
  end

  local ok, supported = pcall(
    Snacks.image.supports,
    banner
  )
  return ok and supported
end

local function project_root()
  return vim.fs.root(vim.fn.getcwd(), { ".git" })
end

local function truncate_path(path, width)
  if vim.fn.strdisplaywidth(path) <= width then
    return path
  end

  local shortened = vim.fn.pathshorten(path)
  if vim.fn.strdisplaywidth(shortened) <= width then
    return shortened
  end

  return "…" .. path:sub(-width + 1)
end

local function responsive_section(dashboard)
  dashboard.opts.width = dashboard_width(
    dashboard._size.width
  )
end

local function banner_section(dashboard)
  local width = dashboard.opts.width
  local show = can_show_banner(
    dashboard._size.width,
    dashboard._size.height
  ) and banner_width(width) >= 20

  if not show then
    return {
      {
        text = "Neovim for ok-xmonad",
        align = "center",
        padding = 1,
      },
    }
  end

  local image_width = banner_width(width)
  local indent = math.floor((width - image_width) / 2)
  local lines = { string.rep(" ", indent) .. banner_mark }
  for _ = 1, 12 do
    lines[#lines + 1] = ""
  end

  return {
    {
      text = {
        {
          table.concat(lines, "\n"),
          width = width,
          align = "left",
          hl = "title",
        },
      },
      padding = 1,
    },
    {
      text = "Neovim for ok-xmonad",
      align = "center",
      padding = 1,
    },
  }
end

local function project_section(dashboard)
  local cwd = vim.fn.getcwd()
  local root = project_root() or cwd
  local name = vim.fs.basename(root)
  local path_width = math.max(
    8,
    dashboard.opts.width - 14
  )

  return {
    {
      text = {
        { "Project  ", hl = "footer" },
        { name, hl = "title" },
      },
      align = "center",
    },
    {
      text = {
        { "Directory  ", hl = "footer" },
        {
          truncate_path(cwd, path_width),
          hl = "special",
        },
      },
      align = "center",
      padding = 1,
    },
  }
end

local function git_section()
  local cwd = vim.fn.getcwd()
  if not project_root() then
    return
  end

  local status = vim.fn.systemlist({
    "git", "-C", cwd, "status", "--short", "--branch",
  })
  if vim.v.shell_error ~= 0 then
    return
  end

  local branch = (status[1] or "Git")
    :gsub("^##%s*", "")
  local changes = math.max(0, #status - 1)
  local change_text = changes == 0
    and "working tree clean"
    or (changes .. " changed files")

  return {
    {
      text = {
        { "Git  ", hl = "footer" },
        { branch, hl = "special" },
      },
      align = "center",
    },
    {
      text = change_text,
      align = "center",
      padding = 1,
    },
  }
end

local function menu_section(dashboard)
  if dashboard.opts.width < 44 then
    return {
      text = {
        { "[e]Tree", hl = "key" },
        { " " },
        { "[t]Theme", hl = "key" },
        { " " },
        { "[q]Quit", hl = "key" },
      },
      align = "center",
      padding = 1,
    }
  end

  return {
    text = {
      { "[e] Neo-tree", hl = "key" },
      { "    " },
      { "[t] Colorscheme", hl = "key" },
      { "    " },
      { "[q] Quit", hl = "key" },
    },
    align = "center",
    padding = 1,
  }
end

local function footer_section()
  local version = vim.version()
  local colorscheme = vim.g.colors_name or "default"

  return {
    {
      text = {
        {
          ("Neovim %d.%d.%d  ·  %s"):format(
            version.major,
            version.minor,
            version.patch,
            colorscheme
          ),
          hl = "footer",
        },
      },
      align = "center",
      padding = 1,
    },
    Snacks.dashboard.sections.startup({ icon = "" }),
  }
end

local function close_banner()
  if banner_placement then
    banner_placement:close()
    banner_placement = nil
  end
end

local function show_banner()
  close_banner()

  local buf = vim.api.nvim_get_current_buf()
  local win = vim.api.nvim_get_current_win()
  if vim.bo[buf].filetype ~= "snacks_dashboard" then
    return
  end

  local screen_width = vim.api.nvim_win_get_width(win)
  local screen_height = vim.api.nvim_win_get_height(win)
  local width = dashboard_width(screen_width)
  if not can_show_banner(screen_width, screen_height) then
    return
  end

  local image_width = banner_width(width)
  if image_width < 20 then
    return
  end

  local lines = vim.api.nvim_buf_get_lines(
    buf, 0, -1, false
  )
  for row, line in ipairs(lines) do
    local start = line:find(banner_mark, 1, true)
    if start then
      local col = start - 1
      banner_placement = require(
        "snacks.image.placement"
      ).new(buf, banner, {
        pos = { row, col },
        range = {
          row,
          col,
          math.min(row + 12, #lines),
          col + #banner_mark,
        },
        width = image_width,
        max_width = image_width,
        height = 12,
        max_height = 12,
        conceal = true,
        auto_resize = true,
      })
      return
    end
  end
end

local function setup_dashboard_actions()
  local group = vim.api.nvim_create_augroup(
    "CustomSnacksDashboard",
    { clear = true }
  )

  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "SnacksDashboardOpened",
    callback = function()
      local buf = vim.api.nvim_get_current_buf()
      vim.keymap.set("n", "e", function()
        require("neo-tree.command").execute({
          action = "focus",
          source = "filesystem",
          position = "float",
          dir = vim.fn.getcwd(),
        })
      end, { buffer = buf, desc = "Open Neo-tree" })

      vim.keymap.set("n", "t", function()
        Snacks.picker.colorschemes()
      end, { buffer = buf, desc = "Choose colorscheme" })

      vim.keymap.set("n", "q", "<Cmd>qa<CR>", {
        buffer = buf,
        desc = "Quit Neovim",
      })
    end,
  })

  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "SnacksDashboardUpdatePre",
    callback = close_banner,
  })
  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "SnacksDashboardUpdatePost",
    callback = show_banner,
  })
  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "SnacksDashboardClosed",
    callback = close_banner,
  })
end

return {
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    init = setup_dashboard_actions,
    opts = {
      dashboard = {
        enabled = true,
        width = 64,
        sections = {
          responsive_section,
          banner_section,
          project_section,
          git_section,
          menu_section,
          footer_section,
        },
      },
      image = {
        enabled = true,
        doc = { enabled = false },
      },
      picker = {
        enabled = true,
      },
    },
  },
}
