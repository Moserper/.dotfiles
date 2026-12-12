local root_markers = { ".git", "lua", "package.json", "Makefile", "Cargo.toml", "go.mod", "pyproject.toml" }

local function root_dir()
    return vim.fs.root(0, root_markers)
end

-- Root folder name, only when the root is not the cwd.
local function root_name()
    local root = root_dir()
    if root and root ~= vim.fn.getcwd() then
        return vim.fn.fnamemodify(root, ":t")
    end
    return ""
end

-- Full path relative to the root (or cwd), plus a modified marker.
local function pretty_path()
    local name = vim.api.nvim_buf_get_name(0)
    if name == "" then
        return ""
    end
    local rel = vim.fs.relpath(root_dir() or vim.fn.getcwd(), name) or vim.fn.fnamemodify(name, ":~")
    local parts = vim.split(rel, "/", { plain = true, trimempty = true })
    return table.concat(parts, "/") .. (vim.bo.modified and " ●" or "")
end

local function recording()
    local reg = vim.fn.reg_recording()
    return reg ~= "" and ("recording @" .. reg) or ""
end

return {
    {
        -- cmdheight 0 leaves no row for ":" at the bottom, so show it as a floating box near the top
        "rachartier/tiny-cmdline.nvim",
        lazy = false,
        init = function()
            vim.o.cmdheight = 0
            vim.g.tiny_cmdline = {
                position = { x = "50%", y = "20%" },
            }
            -- Messages and the cmdline go through ui2; msg.targets decides where each kind lands.
            local ui2_opts = {
                enable = true,
                msg = {
                    targets = {
                        [""] = "msg",
                        empty = "cmd",
                        bufwrite = "msg",
                        confirm = "cmd",
                        emsg = "pager",
                        echo = "msg",
                        echomsg = "msg",
                        echoerr = "pager",
                        completion = "cmd",
                        list_cmd = "pager",
                        lua_error = "pager",
                        lua_print = "msg",
                        progress = "pager",
                        rpc_error = "pager",
                        quickfix = "msg",
                        search_cmd = "cmd",
                        search_count = "cmd",
                        shell_cmd = "pager",
                        shell_err = "pager",
                        shell_out = "pager",
                        shell_ret = "msg",
                        undo = "msg",
                        verbose = "pager",
                        wildlist = "cmd",
                        wmsg = "msg",
                        typed_cmd = "cmd",
                    },
                    cmd = { height = 0.5 },
                    dialog = { height = 0.5 },
                    msg = { height = 0.3, timeout = 5000 },
                    pager = { height = 0.5 },
                },
            }
            -- 0.13 removed ui2's msg.msg.timeout and msg.cmd.height (enable() errors on them) and moved
            -- both to 'messagesopt' ("timeout" ms, "maxheight" % of 'lines'); 0.12 rejects those items.
            if vim.fn.has("nvim-0.13") == 1 then
                ui2_opts.msg.msg.timeout = nil
                ui2_opts.msg.cmd = nil
                vim.opt.messagesopt:append({ "timeout:5000", "maxheight:50" })
            end
            require("vim._core.ui2").enable(ui2_opts)
            -- ui2 opens a pager window when <CR> follows multi-line output, and only maps "q" to close it.
            -- Esc and <CR> do nothing there, so add them (stock hit-enter accepts Esc, <CR> and <Space>).
            -- <Space> is left alone: it is the leader.
            vim.api.nvim_create_autocmd("FileType", {
                pattern = "pager",
                callback = function(ev)
                    for _, lhs in ipairs({ "<Esc>", "<CR>" }) do
                        vim.keymap.set("n", lhs, "<Cmd>wincmd c<CR>", { buffer = ev.buf, desc = "Close message pager" })
                    end
                end,
            })
        end,
    },
    {
        -- One icon source: also answers require("nvim-web-devicons") for plugins that ask for it.
        "echasnovski/mini.icons",
        lazy = true,
        config = function()
            require("mini.icons").setup()
            MiniIcons.mock_nvim_web_devicons()
        end,
    },
    {
        -- Loaded at start: lualine's README documents no lazy trigger, so none is used (avoids a flash of the default bar).
        "nvim-lualine/lualine.nvim",
        lazy = false,
        dependencies = { "echasnovski/mini.icons" },
        config = function()
            require("lualine").setup({
                options = { theme = "auto", globalstatus = true },
                sections = {
                    lualine_a = { "mode" },
                    lualine_b = { "branch" },
                    lualine_c = { root_name, { "filetype", icon_only = true }, pretty_path },
                    lualine_x = { recording, "diagnostics", "diff" },
                    lualine_y = { "progress" },
                    lualine_z = { "location" },
                },
            })
            -- reg_recording() is still set inside RecordingLeave, so refresh on the next tick.
            vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
                callback = function()
                    vim.schedule(function() require("lualine").refresh() end)
                end,
            })
        end,
    },
}
