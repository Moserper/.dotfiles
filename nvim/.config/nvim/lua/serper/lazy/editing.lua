return {
    {
        "kylechui/nvim-surround",
        keys = { "ys", "yS", "ds", "cs", "cS", { "S", mode = "x" }, { "gS", mode = "x" } },
        config = function()
            require("nvim-surround").setup({})
        end,
    },
    {
        "stevearc/conform.nvim",
        event = "BufWritePre",
        cmd = { "ConformInfo" },
        config = function()
            local util = require("conform.util")
            local mason_bin = vim.fn.stdpath("data") .. "/mason/bin/prettier"
            local ft = {}
            for _, f in ipairs({
                "typescript", "typescriptreact", "javascript", "javascriptreact",
                "json", "yaml", "markdown", "css", "html",
            }) do
                ft[f] = { "prettier" }
            end
            require("conform").setup({
                formatters_by_ft = ft,
                formatters = {
                    prettier = {
                        -- project-local node_modules/.bin/prettier first, then mason's, then PATH
                        command = function(self, ctx)
                            local cmd = util.from_node_modules("prettier")(self, ctx)
                            if vim.fn.executable(cmd) == 1 then
                                return cmd
                            end
                            if vim.fn.executable(mason_bin) == 1 then
                                return mason_bin
                            end
                            return cmd
                        end,
                    },
                },
                format_on_save = { timeout_ms = 2000, lsp_format = "fallback" },
            })
        end,
    },
    {
        "nvim-mini/mini.pairs",
        event = { "InsertEnter", "CmdlineEnter" },
        opts = {
            modes = { insert = true, command = true, terminal = false },
        },
    },
}
