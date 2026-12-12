-- nnn picker in a floating terminal, built on Neovim's own terminal.
local M = {}

local function float(cmd, opts)
  opts = opts or {}
  local buf = vim.api.nvim_create_buf(false, true)
  local w = math.floor(vim.o.columns * 0.9)
  local h = math.floor(vim.o.lines * 0.85)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = w,
    height = h,
    row = math.floor((vim.o.lines - h) / 2) - 1,
    col = math.floor((vim.o.columns - w) / 2),
    style = "minimal",
    border = "rounded",
  })
  local job = vim.fn.jobstart(cmd, {
    term = true,
    cwd = opts.cwd,
    env = opts.env,
    on_exit = function(_, code)
      vim.schedule(function()
        if vim.api.nvim_win_is_valid(win) then
          vim.api.nvim_win_close(win, true)
        end
        if vim.api.nvim_buf_is_valid(buf) then
          vim.api.nvim_buf_delete(buf, { force = true })
        end
        if opts.on_exit then
          opts.on_exit(code)
        end
      end)
    end,
  })
  vim.cmd.startinsert()
  return { buf = buf, win = win, job = job }
end
M._float = float

-- Parse nnn's `-p` result file: one path per line (a NUL separator is accepted too).
function M.parse_picks(content)
  local sep = content:find("\0", 1, true) and "\0" or "\n"
  local out = {}
  for _, p in ipairs(vim.split(content, sep, { plain = true })) do
    if p ~= "" then
      out[#out + 1] = p
    end
  end
  return out
end

function M.nnn_env()
  local blk, chr, dir, exe, reg, hard, sym, miss, orph, fifo, sock, other =
    "04", "04", "04", "00", "00", "00", "06", "00", "01", "0F", "0F", "02"
  local home = vim.env.HOME
  return {
    NNN_COLORS = "2136",
    NNN_FCOLORS = blk .. chr .. dir .. exe .. reg .. hard .. sym .. miss .. orph .. fifo .. sock .. other,
    NNN_BMS = ("d:%s/w/d;s:%s/.dotfiles;l:%s/w/l;t:%s/Desktop;o:%s/Downloads;m:%s/m;"):format(
      home, home, home, home, home, home),
    -- nnn counts nesting in NNNLVL; reset it so a nvim started from inside nnn still gets a picker.
    NNNLVL = "0",
  }
end

function M.nnn_cmd(tmp)
  local start = vim.fn.expand("%:p")
  if start == "" or vim.fn.filereadable(start) ~= 1 then
    start = vim.fn.getcwd()
  end
  return { "nnn", "-p", tmp, start }
end

function M.nnn()
  if vim.fn.executable("nnn") ~= 1 then
    vim.notify("nnn not found on PATH", vim.log.levels.ERROR)
    return
  end
  local tmp = vim.fn.tempname()
  return float(M.nnn_cmd(tmp), {
    env = M.nnn_env(),
    on_exit = function()
      local f = io.open(tmp, "rb")
      if not f then
        return
      end
      local content = f:read("*a")
      f:close()
      os.remove(tmp)
      for _, p in ipairs(M.parse_picks(content)) do
        vim.cmd.edit(vim.fn.fnameescape(p))
      end
    end,
  })
end

return M
