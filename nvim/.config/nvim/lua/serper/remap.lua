vim.g.mapleader = " "

local map = vim.keymap.set

-- Everything is `lhs, rhs, desc`; `extra` adds map options (remap, silent, ...).
local function m(modes, lhs, rhs, desc, extra)
  map(modes, lhs, rhs, vim.tbl_extend("force", { desc = desc }, extra or {}))
end

-- ============================================================================
-- PART 1: keys that need no plugin
-- ============================================================================

-- ---- Editing ---------------------------------------------------------------
m("x", "J", ":m '>+1<CR>gv=gv", "move selection down")
m("x", "K", ":m '<-2<CR>gv=gv", "move selection up")
m("n", "J", "mzJ`z", "join lines, keep cursor")
m("n", "=ap", "ma=ap'a", "reindent paragraph, keep cursor")
-- Toggle comment on ⌘/ (WezTerm sends Ctrl-/ = 0x1f, which nvim reads as <C-_>); gc/gcc are built in.
m("n", "<C-_>", "gcc", "toggle comment on line", { remap = true })
m("x", "<C-_>", "gc", "toggle comment on selection", { remap = true })
m("n", "<C-/>", "gcc", "toggle comment on line", { remap = true })
m("x", "<C-/>", "gc", "toggle comment on selection", { remap = true })

-- delete / paste without clobbering a register
m({ "n", "x" }, "<leader>d", [["_d]], "delete to black hole")
m("n", "<leader>D", [["_dd]], "delete line to black hole")
-- `"_dP` only makes sense in visual mode (in normal mode `"_d` would wait for a motion).
m("x", "<leader>p", [["_dP]], "paste over selection, keep register")

-- line edits: split after "," / append "," or "." / split before "."
m("n", "<leader>l", [[f,a<CR><Esc>==]], "split line after next ','")
m("n", "<leader>,", [[A,<Esc>==]], "append ',' to line")
m("n", "<leader>.", [[A.<Esc>==]], "append '.' to line")
m("n", "<leader>;", [[f.i<CR><Esc>==]], "split line before next '.'")

-- replace the word under the cursor in the file; leaves the command line open
m("n", "<leader>r", [[:%s/<C-r><C-w>/<C-r><C-w>/gI<Left><Left><Left>]], "replace word under cursor (cmdline)")
m("x", "<leader>r", [["hy:%s/<C-r>h//g<CR>]], "delete selected text in whole file")

m("x", "<leader>s", [[di<CR><Esc>p==]], "split line at selection (di<CR><Esc>p==)")
-- Vim lookbehind: \w\@<= (one \w is enough). Left on the command line without <CR>.
m("x", "<leader>i", [[:s/\w\@<= .*//]], "cmdline: cut from first space after a word (no Enter)")

-- ---- Clipboard -------------------------------------------------------------
map({ "n", "x" }, "<leader>y", [["+y]], { desc = "yank to system clipboard" })
m("n", "<leader>Y", [["+Y]], "yank line to system clipboard")
m("x", "<C-c>", [["+y]], "yank to system clipboard")
m("x", "<C-v>", [["+p]], "paste system clipboard")
-- Replace the selection with the system clipboard and leave the unnamed register as it was.
m("x", "p", function()
  local saved = vim.fn.getreginfo('"')
  vim.cmd([[normal! "+p]])
  vim.fn.setreg('"', saved)
end, "paste system clipboard over selection, keep unnamed register")

-- ---- Scrolling: move, then centre the cursor -------------------------------
for _, k in ipairs({ "n", "N", "#", "*", "{", "}", "<C-u>", "<C-d>" }) do
  m({ "n", "x" }, k, k .. "zz", "move then centre (" .. k .. "zz)")
end

-- ---- Files and buffers -----------------------------------------------------
m("n", "<leader>]", "<cmd>bnext<CR>", "next buffer")
m("n", "<leader>[", "<cmd>bprevious<CR>", "previous buffer")
m("n", "<leader>x", "<cmd>!chmod +x %<CR>", "chmod +x current file", { silent = true })
m("n", "<leader><leader>", function() vim.cmd("so") end, "source current file")

-- ---- Quickfix and location lists -------------------------------------------
m("n", "<C-k>", "<cmd>cnext<CR>zz", "next quickfix item")
m("n", "<C-j>", "<cmd>cprev<CR>zz", "previous quickfix item")
m("n", "<leader>k", "<cmd>lnext<CR>zz", "next location list item")
m("n", "<leader>j", "<cmd>lprev<CR>zz", "previous location list item")

-- ---- Misc ------------------------------------------------------------------
m("i", "<C-c>", "<Esc>", "leave insert mode")
m("n", "Q", "<nop>", "disable Ex mode")

-- In an oil buffer the name is oil:///dir/, so take the entry under the cursor instead.
local function current_path()
  if vim.bo.filetype == "oil" then
    local oil = require("oil")
    local entry, dir = oil.get_cursor_entry(), oil.get_current_dir()
    if not dir then return nil end
    if not entry then return dir end
    return dir .. entry.name .. (entry.type == "directory" and "/" or "")
  end
  return vim.fn.expand("%:p")
end
m("n", "<M-c>", function()
  local p = current_path()
  if not p then return end
  vim.fn.setreg("+", p)
  vim.notify("copied: " .. p)
end, "copy absolute path to +")
m("n", "<M-C>", function()
  local p = current_path()
  if not p then return end
  p = vim.fn.fnamemodify(p, ":.")
  vim.fn.setreg("+", p)
  vim.notify("copied: " .. p)
end, "copy path relative to cwd to +")

-- ---- tmux ------------------------------------------------------------------
-- tmux-sessionizer lives in ~/.local/scripts, which is on PATH for nvim and the tmux server.
m("n", "<C-f>", "<cmd>silent !tmux neww tmux-sessionizer<CR>", "tmux: open sessionizer in a new window")

-- ---- LSP (Neovim built-in) -------------------------------------------------
-- The gr* / gO / ]d / [d / insert <C-s> defaults come with Neovim and are not remapped here
-- (except grr, see the snacks section).
m("n", "<leader>zig", "<cmd>lsp restart<cr>", "restart LSP clients")

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("SerperLsp", {}),
  callback = function(e)
    local o = { buffer = e.buf }
    map("n", "K", function() vim.lsp.buf.hover() end, vim.tbl_extend("force", o, { desc = "LSP hover" }))
    map("n", "gK", function() vim.lsp.buf.signature_help() end,
      vim.tbl_extend("force", o, { desc = "LSP signature help" }))
    map("n", "<leader>vd", function() vim.diagnostic.open_float() end,
      vim.tbl_extend("force", o, { desc = "diagnostic float" }))
    -- semantic tokens off
    vim.lsp.semantic_tokens.enable(false, { bufnr = e.buf })
  end,
})

-- ============================================================================
-- PART 2: keys of each plugin
-- ============================================================================

-- ---- snacks.nvim -----------------------------------------------------------
-- remap.lua loads before plugins, so every rhs requires snacks when the key is pressed.
local function snacks() return require("snacks") end

m("n", ";f", function() snacks().picker.files() end, "find files")
m("n", ";r", function() snacks().picker.grep() end, "live grep")
m("n", ";e", function() snacks().picker.diagnostics() end, "diagnostics")
m("n", ";g", function() require("serper.lazygit").open() end, "lazygit")
m("n", "<leader>vh", function() snacks().picker.help() end, "help tags")
m("n", "\\\\", function()
  snacks().picker.buffers({
    confirm = function(picker, item)
      picker:close()
      if not item then
        return
      end
      -- If the buffer is already shown in a window (any tab), jump to that window
      -- instead of opening it here.
      vim.schedule(function()
        for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
          for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
            if vim.api.nvim_win_get_buf(win) == item.buf then
              vim.api.nvim_set_current_tabpage(tab)
              vim.api.nvim_set_current_win(win)
              return
            end
          end
        end
        vim.api.nvim_set_current_buf(item.buf)
      end)
    end,
  })
end, "list buffers")
m("n", "gd", function() snacks().picker.lsp_definitions({ jump = { reuse_win = false } }) end,
  "LSP go to definition")
-- Overrides Neovim's default grr (vim.lsp.buf.references).
m("n", "grr", function() snacks().picker.lsp_references() end, "LSP references")
m("n", "<leader>cR", function() snacks().rename.rename_file() end, "rename file")

-- ---- oil.nvim --------------------------------------------------------------
m("n", "sf", function() require("oil").open_float(nil, { preview = {} }) end, "file explorer (float)")
vim.keymap.set("n", "<leader>pv", vim.cmd.Oil)

-- ---- codediff.nvim ---------------------------------------------------------
m("n", "<leader>gv", "<cmd>CodeDiff<cr>", "CodeDiff: working tree")
m("n", "<leader>gh", "<cmd>CodeDiff history %<cr>", "CodeDiff: history of current file")
m("n", "<leader>gH", "<cmd>CodeDiff history<cr>", "CodeDiff: history of repo")

-- ---- conform.nvim ----------------------------------------------------------
m({ "n", "x" }, "<leader>f", function() require("conform").format() end, "format code")

-- ---- nvim-surround ---------------------------------------------------------
-- ys / cs / ds come from the plugin's lazy `keys` (lazy/editing.lua).
m("n", "<leader>'", [[viwS']], "surround word with '", { remap = true })

-- ---- nnn -------------------------------------------------------------------
m("n", "<leader>e", function() require("serper.terminals").nnn() end, "nnn file picker (float)")
