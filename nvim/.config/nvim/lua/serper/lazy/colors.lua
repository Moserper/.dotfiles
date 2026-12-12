function ColorMyPencils(color)
	color = color or "rose-pine-moon"
	vim.cmd.colorscheme(color)
end

return {

    {
        "rose-pine/neovim",
        name = "rose-pine",
        lazy = false,
        priority = 1000,
        config = function()
            require('rose-pine').setup({
                -- Now moon, dark + transparent. For dawn (light, solid): transparency = false + ColorMyPencils("rose-pine-dawn").
                -- For main (darker): keep transparency = true + ColorMyPencils("rose-pine-main")
                styles = {
                    transparency = true,
                    italic = false,
                },
            })

            ColorMyPencils();
        end
    },

}
