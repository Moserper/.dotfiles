local M = {}

-- Window lazygit was launched from. Files picked in lazygit (`e`) are edited there,
-- so they reuse that pane instead of landing in a new tab or the first window.
local origin_win = nil

-- Open lazygit and remember the focused window as the target for picked files.
function M.open()
  origin_win = vim.api.nvim_get_current_win()
  require("snacks").lazygit()
end

-- Focus the window lazygit was launched from, so the following `nvim --remote <file>`
-- edits there. Does nothing when that window is gone; --remote then uses the current window.
function M.focus_origin()
  if origin_win and vim.api.nvim_win_is_valid(origin_win) then
    pcall(vim.api.nvim_set_current_win, origin_win)
  end
end

-- $NVIM is the RPC socket of the nvim that launched lazygit.
local nvim_server = 'nvim --server "$NVIM"'

-- Refocus the launch window from inside lazygit's terminal. <Cmd> works in any mode.
local focus_launch_pane = nvim_server
  .. [[ --remote-send '<Cmd>lua require("serper.lazygit").focus_origin()<CR>']]

-- Build a lazygit `os.edit` / `os.editAtLine` command in POSIX sh (lazygit runs it with
-- `$SHELL -c`; measured: /bin/zsh here). lazygit fills in {{filename}} (shell-quoted) and {{line}}.
-- opts.at_line: also jump to {{line}} after opening.
function M.edit_command(opts)
  local at_line = opts and opts.at_line

  -- No $NVIM: lazygit was started outside nvim, so edit directly.
  local outside_neovim = at_line and "nvim +{{line}} -- {{filename}}" or "nvim -- {{filename}}"

  -- Inside nvim: quit lazygit, return to the launch window, open the file there.
  local inside_neovim = {
    nvim_server .. ' --remote-send "q"',
    focus_launch_pane,
    nvim_server .. " --remote {{filename}}",
  }
  if at_line then
    inside_neovim[#inside_neovim + 1] = nvim_server .. ' --remote-send ":{{line}}<CR>"'
  end

  return ('if [ -z "$NVIM" ]; then %s; else %s; fi'):format(
    outside_neovim,
    table.concat(inside_neovim, "; ")
  )
end

return M
