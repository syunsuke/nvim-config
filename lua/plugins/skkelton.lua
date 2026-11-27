--[[
denoとskk辞書のインストールが必要
ArchLinuxの場合、以下のコマンドでインストール

$ sudo pacman -S deno skk-jisyo 

--]]

return {
    {
        'vim-skk/skkeleton',

        dependencies = {
            'vim-denops/denops.vim',
        },

        event = "InsertEnter",

        keys = {
            { "jk", "<Plug>(skkeleton-enable)", mode = { "i", "c", "t"}, desc = "start skkeleton" },
        },

        config = function()
            vim.fn['skkeleton#config']({
                globalDictionaries = {
                    "/usr/share/skk/SKK-JISYO.L",
                    "/usr/share/skk/SKK-JISYO.geo",
                    "/usr/share/skk/SKK-JISYO.jinmei",
                    "/usr/share/skk/SKK-JISYO.lisp",
                    "/usr/share/skk/SKK-JISYO.law",
                },
                eggLikeNewline = true,
                keepState = true,
                showCandidatesCount = 4,
                registerConvertResult = true,
                markerHenkan = "[変換]",
                markerHenkanSelect = "[選択]",
            })

        end,
    },
}

