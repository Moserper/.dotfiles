-- Thai SARA AM (ำ, U+0E33): nvim >=0.11 counts consonant+ำ as one 1-cell grapheme, tmux and
-- WezTerm count it 2 cells. Every ำ makes the real line one cell longer than nvim thinks, so a
-- full-width line autowraps into the next row: ghost rows and shifted lines when scrolling.
-- Fix: turn off terminal autowrap (DECAWM) while nvim runs, so the overflow clips at the right
-- edge instead. Restored on exit/suspend so the shell gets wrap back.
-- `:mode` (not `redraw!`) is needed after resume: the TUI only repaints cells it thinks changed.
-- Measured 2026-12-11 in tmux 3.6 + nvim 0.12.7 (`nvim_ui_send` is 0.12+).
-- nvim 0.13 counts consonant+ำ as 2 cells (neovim PR #41821), matching the terminal: nothing to do.
if vim.fn.strdisplaywidth("คำ") >= 2 then
  return
end

local group = vim.api.nvim_create_augroup("user_thai_nowrap", { clear = true })

local function ui_send(s)
  pcall(vim.api.nvim_ui_send, s)
end

local function nowrap_and_repaint()
  ui_send("\27[?7l")
  vim.schedule(function()
    vim.cmd("mode")
  end)
end

vim.api.nvim_create_autocmd({ "UIEnter", "VimResume" }, { group = group, callback = nowrap_and_repaint })
vim.api.nvim_create_autocmd({ "VimResized", "FocusGained" }, {
  group = group,
  callback = function() ui_send("\27[?7l") end,
})
vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
  group = group,
  callback = function() ui_send("\27[?7h") end,
})

-- Loaded after the UI attached (e.g. lazily): apply once now.
if vim.v.vim_did_enter == 1 then
  nowrap_and_repaint()
end
