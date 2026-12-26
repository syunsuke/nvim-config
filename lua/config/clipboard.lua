if vim.fn.has("wsl") == 1 then
  vim.g.clipboard = {
    name = "WslClipboard",
    copy = {
      ["+"] = {
        "powershell.exe",
        "-NoProfile",
        "-Command",
        [=[[Console]::InputEncoding = [System.Text.Encoding]::UTF8; Set-Clipboard -Value ([Console]::In.ReadToEnd())]=],
      },
      ["*"] = {
        "powershell.exe",
        "-NoProfile",
        "-Command",
        [=[[Console]::InputEncoding = [System.Text.Encoding]::UTF8; Set-Clipboard -Value ([Console]::In.ReadToEnd())]=],
      },
    },
    paste = {
      ["+"] = {
        "powershell.exe",
        "-NoProfile",
        "-Command",
        [=[[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; [Console]::Out.Write((Get-Clipboard -Raw).Replace("`r", ""))]=],
      },
      ["*"] = {
        "powershell.exe",
        "-NoProfile",
        "-Command",
        [=[[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; [Console]::Out.Write((Get-Clipboard -Raw).Replace("`r", ""))]=],
      },
    },
    cache_enabled = 0,
  }
end
