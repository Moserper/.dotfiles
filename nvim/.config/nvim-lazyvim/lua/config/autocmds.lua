-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Relative numbers in normal mode, absolute in insert mode or when the window loses focus.
-- Only acts on windows that already have `number` set (leaves dashboards, pickers, explorers alone).
local numbertoggle = vim.api.nvim_create_augroup("user_numbertoggle", { clear = true })
vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "InsertLeave" }, {
  group = numbertoggle,
  callback = function()
    if vim.wo.number and vim.api.nvim_get_mode().mode:sub(1, 1) ~= "i" then
      vim.wo.relativenumber = true
    end
  end,
})
vim.api.nvim_create_autocmd({ "BufLeave", "FocusLost", "InsertEnter" }, {
  group = numbertoggle,
  callback = function()
    if vim.wo.number then
      vim.wo.relativenumber = false
    end
  end,
})

-- Thai SARA AM (ำ): nvim >=0.11 counts consonant+ำ as 1 cell, tmux/WezTerm as 2, so a full-width
-- line overflows and autowraps into the next row (ghost rows when scrolling). Turn off terminal
-- autowrap (DECAWM) while nvim runs so the overflow clips at the right edge instead.
-- Restored on exit/suspend. `:mode` (not `redraw!`) forces the TUI to repaint the whole screen.
-- nvim 0.13 counts consonant+ำ as 2 cells (neovim PR #41821): skip there.
if vim.fn.strdisplaywidth("คำ") < 2 then
  local thai_nowrap = vim.api.nvim_create_augroup("user_thai_nowrap", { clear = true })
  local function ui_send(s)
    pcall(vim.api.nvim_ui_send, s)
  end
  local function nowrap_and_repaint()
    ui_send("\27[?7l")
    vim.schedule(function()
      vim.cmd("mode")
    end)
  end
  vim.api.nvim_create_autocmd({ "UIEnter", "VimResume" }, { group = thai_nowrap, callback = nowrap_and_repaint })
  -- This file loads on VeryLazy, after UIEnter has already fired: apply once now.
  if vim.v.vim_did_enter == 1 then
    nowrap_and_repaint()
  end
  vim.api.nvim_create_autocmd({ "VimResized", "FocusGained" }, {
    group = thai_nowrap,
    callback = function()
      ui_send("\27[?7l")
    end,
  })
  vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
    group = thai_nowrap,
    callback = function()
      ui_send("\27[?7h")
    end,
  })
end
