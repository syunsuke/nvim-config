-- plugins/quarto.lua
-- ~/.config/nvim/lua/plugins/quarto.lua

-- ~/.config/nvim/lua/plugins/quarto.lua

local function init_uv_molten()
    local file = vim.api.nvim_buf_get_name(0)

    local pyproject = vim.fs.find("pyproject.toml", {
        path = vim.fs.dirname(file),
        upward = true,
    })[1]

    if not pyproject then
        vim.notify(
            "pyproject.toml not found",
            vim.log.levels.WARN
        )
        return
    end

    local root = vim.fs.dirname(pyproject)
    local project_name = vim.fs.basename(root)

    local python = root .. "/.venv/bin/python"

    if vim.fn.executable(python) ~= 1 then
        vim.notify(
            ".venv Python not found: " .. python,
            vim.log.levels.ERROR
        )
        return
    end

    local kernel_dir =
        vim.fn.expand("~/.local/share/jupyter/kernels/")
        .. project_name

    if vim.fn.isdirectory(kernel_dir) == 0 then
        vim.notify(
            "Creating Jupyter kernel: " .. project_name
        )

        local result = vim.fn.system({
            python,
            "-m",
            "ipykernel",
            "install",
            "--user",
            "--name",
            project_name,
            "--display-name",
            "Python (" .. project_name .. ")",
        })

        if vim.v.shell_error ~= 0 then
            vim.notify(
                "Failed to create kernel:\n" .. result,
                vim.log.levels.ERROR
            )
            return
        end
    end

    vim.cmd("MoltenInit " .. project_name)

    vim.notify(
        "Molten kernel: " .. project_name
    )
end


return {
    {
        "quarto-dev/quarto-nvim",

        dependencies = {
            "jmbuhr/otter.nvim",
            "nvim-treesitter/nvim-treesitter",
        },

        init = function()
            -- .qmd の filetype は quarto だが、
            -- Tree-sitterではMarkdown parserを使用
            vim.treesitter.language.register(
                "markdown",
                "quarto"
            )
        end,

        opts = {
            codeRunner = {
                enabled = true,
                default_method = "molten",
            },
        },

        keys = {
            {
                "<leader>rc",
                function()
                    require("quarto.runner").run_cell()
                end,
                desc = "Run current Quarto cell",
            },

            {
                "<leader>ra",
                function()
                    require("quarto.runner").run_all()
                end,
                desc = "Run all Quarto cells",
            },
        },
    },

    {
        "benlubas/molten-nvim",

        version = "^1.0.0",
        build = ":UpdateRemotePlugins",

        init = function()
             -- Moltenの表示設定
            vim.g.molten_auto_open_output = false
            vim.g.molten_output_virt_lines = true
            vim.g.molten_virt_text_output = true
            vim.api.nvim_create_autocmd("FileType", {
                pattern = "quarto",

                callback = function()
                    -- Quarto / Otter
                    require("quarto").activate()

                    -- 現在のuvプロジェクトを検出してMolten起動
                    init_uv_molten()
                end,
            })
        end,

        keys = {
            {
                "<leader>mi",
                init_uv_molten,
                desc = "Initialize Molten for uv project",
            },

            {
                "<leader>ro",
                function()
                    vim.cmd("MoltenShowOutput")
                    vim.cmd("noautocmd MoltenEnterOutput")
                end,
                desc = "Open and enter Molten output",
            },
        },
    },
}




--return {
--    {
--        "quarto-dev/quarto-nvim",
--
--        dependencies = {
--            "jmbuhr/otter.nvim",
--            "nvim-treesitter/nvim-treesitter",
--        },
--
--        init = function()
--            -- Quarto (.qmd) は Tree-sitter では Markdown として解析する
--            vim.treesitter.language.register("markdown", "quarto")
--        end,
--
--        opts = {
--            codeRunner = {
--                enabled = true,
--                default_method = "molten",
--            },
--        },
--
--        keys = {
--            -- 現在のセルを実行
--            {
--                "<leader>rc",
--                function()
--                    require("quarto.runner").run_cell()
--                end,
--                desc = "Run current Quarto cell",
--            },
--
--            -- 全セルを実行
--            {
--                "<leader>ra",
--                function()
--                    require("quarto.runner").run_all()
--                end,
--                desc = "Run all Quarto cells",
--            },
--        },
--    },
--
--    {
--        "benlubas/molten-nvim",
--
--        version = "^1.0.0",
--        build = ":UpdateRemotePlugins",
--
--        init = function()
--            -- Quartoファイルを開いたら自動初期化
--            vim.api.nvim_create_autocmd("FileType", {
--                pattern = "quarto",
--
--                callback = function()
--                    -- quarto-nvim / otter を有効化
--                    require("quarto").activate()
--
--                    -- Molten の Jupyter kernel を起動
--                    vim.cmd("MoltenInit python3")
--                end,
--            })
--        end,
--
--        keys = {
--            -- 必要なときの手動初期化
--            {
--                "<leader>mi",
--                "<cmd>MoltenInit python3<cr>",
--                desc = "Initialize Molten (python3)",
--            },
--        },
--    },
--}
--


--return {
--    {
--        "quarto-dev/quarto-nvim",
--        dependencies = {
--            "jmbuhr/otter.nvim",
--            "nvim-treesitter/nvim-treesitter",
--        },
--
--        opts = {
--            codeRunner = {
--                enabled = true,
--                default_method = "molten",
--            },
--        },
--    },
--
--    {
--        "benlubas/molten-nvim",
--        version = "^1.0.0",
--        build = ":UpdateRemotePlugins",
--    },
--
--}
