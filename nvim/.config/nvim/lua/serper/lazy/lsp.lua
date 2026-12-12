return {
    "neovim/nvim-lspconfig",
    -- Lazy: servers must attach to the first buffer, so load before any file is read.
    -- mason must load here too: it puts mason/bin on PATH, which the servers need.
    event = { "BufReadPre", "BufNewFile" },
    cmd = { "Mason" },
    dependencies = {
        "williamboman/mason.nvim",
        "williamboman/mason-lspconfig.nvim",
        "hrsh7th/cmp-nvim-lsp",
    },

    config = function()
        local cmp_lsp = require("cmp_nvim_lsp")
        local capabilities = vim.tbl_deep_extend(
            "force",
            {},
            vim.lsp.protocol.make_client_capabilities(),
            cmp_lsp.default_capabilities())

        -- nvim-lspconfig README: require('lspconfig') is deprecated in favour of vim.lsp.config / vim.lsp.enable;
        -- mason-lspconfig README: `handlers` is gone, installed servers are enabled via vim.lsp.enable
        -- (automatic_enable = true by default).
        vim.lsp.config("*", { capabilities = capabilities })

        vim.lsp.config("lua_ls", {
            settings = {
                Lua = {
                    runtime = {
                        version = 'LuaJIT',
                    },
                    diagnostics = {
                        globals = { 'vim' },
                    },
                    workspace = {
                        library = vim.api.nvim_get_runtime_file("", true),
                        checkThirdParty = false,
                    },
                    format = {
                        enable = true,
                        -- Put format options here
                        -- NOTE: the value should be STRING!!
                        defaultConfig = {
                            indent_style = "space",
                            indent_size = "2",
                        }
                    },
                }
            }
        })

        require("mason").setup()
        require("mason-lspconfig").setup({
            ensure_installed = {
                "vtsls",
                "pyright",
                "jsonls",
                "yamlls",
                "lua_ls",
            },
        })

        vim.diagnostic.config({
            underline = true,
            update_in_insert = false,
            virtual_text = {
                spacing = 4,
                source = "if_many",
                prefix = "●",
                format = function(diagnostic)
                    return string.format("%s (%s: %s)", diagnostic.message, diagnostic.source, diagnostic.code)
                end,
            },
            severity_sort = true,
            float = {
                focusable = false,
                style = "minimal",
                border = "rounded",
                source = "always",
                header = "",
                prefix = "",
            },
        })
    end
}
