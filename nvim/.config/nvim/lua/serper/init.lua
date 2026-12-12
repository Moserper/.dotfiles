require("serper.set")
require("serper.remap")
require("serper.lazy_init")
require("serper.thai_nowrap")

local augroup = vim.api.nvim_create_augroup
local SerperGroup = augroup('Serper', {})

local autocmd = vim.api.nvim_create_autocmd
local yank_group = augroup('HighlightYank', {})

function R(name)
  require("plenary.reload").reload_module(name)
end

vim.filetype.add({
  extension = {
    templ = 'templ',
  }
})

autocmd('TextYankPost', {
  group = yank_group,
  pattern = '*',
  callback = function()
    vim.highlight.on_yank({
      higroup = 'IncSearch',
      timeout = 40,
    })
  end,
})

autocmd({ "BufWritePre" }, {
  group = SerperGroup,
  pattern = "*",
  command = [[%s/\s\+$//e]],
})

-- Pick up outside edits (e.g. an AI agent writing the file).
-- :h 'autoread' + :h :checktime: an UNMODIFIED buffer whose file changed reloads silently.
-- Triggers: FocusGained (back from another app), BufEnter (switch buffer), CursorHold
-- (updatetime=50, so any short idle), TermLeave (back from a :terminal).
-- Guards: not in the cmdline window or cmdline mode, not while a hit-enter / more prompt is up
-- (mode() "c*", "r*", "!"), since :checktime prints and may prompt there.
vim.o.autoread = true
local function busy()
  local m = vim.fn.mode()
  return vim.fn.getcmdwintype() ~= "" or m:find("^[cr!]") ~= nil
end
-- A conflicted buffer (flag below) that the user later undid back to unmodified is never
-- re-detected: Neovim already recorded the new timestamp. Reload it by hand (measured).
local function reload_stale()
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if vim.b[b].serper_disk_changed and vim.api.nvim_buf_is_loaded(b) and not vim.bo[b].modified
        and vim.bo[b].buftype == "" and vim.fn.filereadable(vim.api.nvim_buf_get_name(b)) == 1 then
      vim.api.nvim_buf_call(b, function() vim.cmd("silent! edit") end)
      vim.b[b].serper_disk_changed = nil
    end
  end
end
autocmd({ 'FocusGained', 'BufEnter', 'CursorHold', 'TermLeave' }, {
  group = SerperGroup,
  callback = function()
    if busy() then return end
    reload_stale()
    vim.cmd("silent! checktime")
  end,
})

-- :h FileChangedShell: with this autocmd Neovim shows no W11/W12 message and no prompt.
-- It fires (see :h autoread) only when the buffer is modified, or the file was deleted.
-- Never reload or touch the buffer then (v:fcs_choice = "" = do nothing); remember the conflict
-- in b:serper_disk_changed so autosave will not overwrite the outside change.
autocmd('FileChangedShell', {
  group = SerperGroup,
  callback = function(e)
    vim.v.fcs_choice = ""
    vim.b[e.buf].serper_disk_changed = true
  end,
})
autocmd({ 'BufWritePost', 'BufReadPost' }, {
  group = SerperGroup,
  callback = function(e) vim.b[e.buf].serper_disk_changed = nil end,
})

-- Autosave on focus loss. Only named, modifiable, writable, normal buffers.
-- Never blocks on a prompt and never overwrites a file changed on disk since the buffer read it:
-- `checktime <buf>` first (fires FileChangedShell above, which flags the conflict), skip flagged
-- buffers, keep their edits, one warning per FocusLost naming every skipped file.
-- vim.schedule: Neovim does not fire FileChangedShell while an autocmd is running (measured: a
-- :checktime made inside FocusLost still printed W12 and the write prompt), so run outside it.
autocmd('FocusLost', {
  group = SerperGroup,
  callback = function()
    vim.schedule(function()
      local skipped = {}
      for _, b in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(b) and vim.bo[b].modified and vim.bo[b].buftype == ""
            and vim.bo[b].modifiable and not vim.bo[b].readonly
            and vim.api.nvim_buf_get_name(b) ~= "" then
          vim.cmd("silent! checktime " .. b) -- FileChangedShell above suppresses prompts in any mode
          if vim.b[b].serper_disk_changed then
            table.insert(skipped, vim.fn.fnamemodify(vim.api.nvim_buf_get_name(b), ":t"))
          else
            vim.api.nvim_buf_call(b, function() vim.cmd("silent! write") end)
          end
        end
      end
      if #skipped > 0 then
        vim.notify("autosave skipped (changed on disk, your edits are kept): " .. table.concat(skipped, ", "),
          vim.log.levels.WARN)
      end
    end)
  end,
})

-- `nvim` with no args (and no piped stdin): reopen the most recent oldfile under the cwd at its last
-- cursor position. nested = true so FileType / treesitter autocmds fire for the buffer opened here.
local serper_stdin = false
autocmd('StdinReadPre', { group = SerperGroup, callback = function() serper_stdin = true end })
autocmd('VimEnter', {
  group = SerperGroup,
  nested = true,
  callback = function()
    if vim.fn.argc() ~= 0 or serper_stdin then return end
    local prefix = vim.fn.getcwd() .. "/"
    for _, f in ipairs(vim.v.oldfiles) do
      if not f:match("^%a[%w+.-]*://") and f:sub(1, #prefix) == prefix and vim.fn.filereadable(f) == 1 then
        vim.cmd.edit(vim.fn.fnameescape(f))
        vim.cmd([[silent! normal! g`"]])
        return
      end
    end
  end,
})
