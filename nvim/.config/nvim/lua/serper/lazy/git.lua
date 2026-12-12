return {
    {
        "esmuellert/codediff.nvim",
        cmd = "CodeDiff",
        opts = {
            explorer = {
                width = 50,
                auto_open_on_cursor = true,
                view_mode = "tree", -- "list" or "tree"
                line_stats = {
                    enabled = true,
                },
            },
            diff = {
                compact = true,
                compact_context_lines = 8,
                compact_sync_folds = true, -- open/close folds in both panes together
            },
            keymaps = {
                view = {},
            },
        },
    },
}
