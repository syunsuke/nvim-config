return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",

        config = function()
            require("nvim-treesitter").install({
                "lua",
                "haskell",
                "rust",
                "vim",
                "vimdoc",
                "python",
                "markdown",
                "markdown_inline",
                "yaml",
            })
        end,
    },
}

