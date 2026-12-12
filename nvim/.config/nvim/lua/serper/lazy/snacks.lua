return {
    {
        "folke/snacks.nvim",
        -- snacks README (Installation): lazy = false, priority = 1000.
        lazy = false,
        priority = 1000,
        ---@type snacks.Config
        opts = {
            picker = {
                enabled = true,
                sources = {
                    files = { hidden = true },
                    grep = { hidden = true },
                },
                layouts = {
                    default = { layout = { width = 0.9, height = 0.9 } },
                },
            },
            lazygit = {
                enabled = true,
                -- Lets snacks write a lazygit theme file and point LG_CONFIG_FILE at it.
                configure = true,
                config = {
                    -- Files picked in lazygit open in the window lazygit was launched from
                    -- (serper.lazygit builds the POSIX sh commands).
                    os = {
                        edit = require("serper.lazygit").edit_command(),
                        editAtLine = require("serper.lazygit").edit_command({ at_line = true }),
                    },
                },
            },
        },
    },
}
