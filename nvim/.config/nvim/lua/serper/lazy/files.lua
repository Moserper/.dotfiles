return {
    {
        "stevearc/oil.nvim",
        lazy = false, -- oil must load at start to take over directory buffers from netrw
        dependencies = { "echasnovski/mini.icons" },
        opts = {
            default_file_explorer = true,
            columns = {
                "icon",
                { "permissions", highlight = "Type" },
                { "size", highlight = "String" },
                { "mtime", highlight = "Keyword" },
            },
            keymaps = {
                ["h"] = { "actions.parent", mode = "n" },
                ["l"] = { "actions.select", mode = "n" },
                ["q"] = { "actions.close", mode = "n" },
            },
            view_options = {
                show_hidden = true,
            },
            float = {
                border = "rounded",
                win_options = {
                    winblend = 0,
                },
                max_width = 200,
            },
            preview_win = {
                update_on_cursor_moved = true,
            },
            lsp_file_methods = {
                enabled = true,
                timeout_ms = 1000,
                autosave_changes = true,
            },
        },
    },
}
