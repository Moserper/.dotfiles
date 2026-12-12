return {
	{
		"nvim-treesitter/nvim-treesitter",
		build = ":TSUpdate",
		lazy = false,
		init = function()
			local parsers = {
				"lua",
				"vim",
				"vimdoc",
				"query",
				"javascript",
				"typescript",
				"tsx",
				"html",
				"css",
				"json",
				"yaml",
				"python",
				"markdown",
				"markdown_inline",
			}

			local group = vim.api.nvim_create_augroup("SerperTreesitter", { clear = true })
			vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
				group = group,
				callback = function()
					if vim.bo.buftype ~= "" then
						return
					end

					pcall(vim.treesitter.start, 0)
				end,
			})

			vim.api.nvim_create_autocmd("User", {
				group = group,
				pattern = "VeryLazy",
				once = true,
				callback = function()
					-- Installing parsers needs the `tree-sitter` CLI; without it every install fails
					-- and the start blocks on a hit-enter prompt.
					if vim.fn.executable("tree-sitter") == 1 then
						require("nvim-treesitter").install(parsers)
					end
				end,
			})
		end,
	},
	{
		"nvim-treesitter/nvim-treesitter-textobjects",
		-- main branch ignores `select.keymaps` in setup; maps are explicit (see its README).
		-- Lazy on the first press of af / if.
		keys = {
			{ "af", mode = { "x", "o" }, desc = "select outer function", function()
				require("nvim-treesitter-textobjects.select").select_textobject("@function.outer", "textobjects")
			end },
			{ "if", mode = { "x", "o" }, desc = "select inner function", function()
				require("nvim-treesitter-textobjects.select").select_textobject("@function.inner", "textobjects")
			end },
		},
		config = function()
			require("nvim-treesitter-textobjects").setup({
				select = { lookahead = true },
			})
		end,
	},
}
