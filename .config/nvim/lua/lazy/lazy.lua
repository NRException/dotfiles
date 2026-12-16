-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = "https://github.com/folke/lazy.nvim.git"
    local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
    if vim.v.shell_error ~= 0 then
        vim.api.nvim_echo({
            { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
            { out,                            "WarningMsg" },
            { "\nPress any key to exit..." },
        }, true, {})
        vim.fn.getchar()
        os.exit(1)
    end
end

vim.opt.rtp:prepend(lazypath)

-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
-- This is also a good place to setup other settings (vim.opt)
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.opt.fillchars = {eob = " "}

-- Setup lazy.nvim
require("lazy").setup({
    spec = {
        {
            'nvim-telescope/telescope.nvim',
            dependencies = { 'nvim-lua/plenary.nvim' }
        },
        {
            "nvim-telescope/telescope-live-grep-args.nvim", 
            dependencies = {'nvim-telescope/telescope.nvim'}
        },
        {
            "nvim-treesitter/nvim-treesitter",
            build = ":TSUpdate",
            branch = "main"

        },
        --LSP Zero (VonHeikemen/lsp-zero.nvim) and Mason
        {'neovim/nvim-lspconfig'},
        {
            'saghen/blink.cmp',
            dependencies = {
                'saghen/blink.lib',
                -- optional: provides snippets for the snippet source
                'rafamadriz/friendly-snippets',
            },
            build = function()
                -- build the fuzzy matcher, optionally add a timeout to `pwait(timeout_ms)`
                -- you can use `gb` in `:Lazy` to rebuild the plugin as needed
                require('blink.cmp').build():pwait()
            end,

            ---@module 'blink.cmp'
            ---@type blink.cmp.Config
            opts = {
                -- 'default' (recommended) for mappings similar to built-in completions (C-y to accept)
                -- 'super-tab' for mappings similar to vscode (tab to accept)
                -- 'enter' for enter to accept
                -- 'none' for no mappings
                --
                -- All presets have the following mappings:
                -- C-space: Open menu or open docs if already open
                -- C-n/C-p or Up/Down: Select next/previous item
                -- C-e: Hide menu
                -- C-k: Toggle signature help (if signature.enabled = true)
                --
                -- See :h blink-cmp-config-keymap for defining your own keymap

                cmdline = {
                    enabled = true,
                    keymap = { preset = 'inherit' },
                    completion = { menu = { auto_show = true } },
                },
                keymap = { preset = 'super-tab' },

                -- (Default) Only show the documentation popup when manually triggered
                completion = {
                    menu = {
                        border = "rounded",
                        -- winhighlight = "Normal:Normal,FloatBorder:FloatBorder,CursorLine:BlinkCmpMenuSelection,Search:None",
                    },
                    documentation = {
                        auto_show=false,
                        window = {
                            border = "rounded",
                            -- winhighlight = "Normal:Normal,FloatBorder:FloatBorder,CursorLine:BlinkCmpDocCursorLine,Search:None",
                        },
                    },
                },
                -- completion = { documentation = { auto_show = false } },

                -- (Default) list of enabled providers defined so that you can extend it
                -- elsewhere in your config, without redefining it, due to `opts_extend`
                sources = { default = { 'lsp', 'path', 'snippets', 'buffer' } },

                -- (Default) Rust fuzzy matcher for typo resistance and significantly better performance
                -- You may use a lua implementation instead by using `implementation = "lua"`
                -- See the fuzzy documentation for more information
                fuzzy = { implementation = "rust" }
            },
        },
        {"williamboman/mason.nvim"},
        {"williamboman/mason-lspconfig.nvim"},
        -- Harpoon 2 ( Cheers Prime :) )
        {
            "ThePrimeagen/harpoon",
            branch = "harpoon2",
            dependencies = { "nvim-lua/plenary.nvim" }
        },
        -- Oil / netrw replacement...
        {
            'stevearc/oil.nvim',
            opts = {},
            -- Optional dependencies
            dependencies = { "nvim-tree/nvim-web-devicons" }, -- use if prefer nvim-web-devicons
        },
        -- UndoTree (now atone.nvim)
        {
            "XXiaoA/atone.nvim",
            cmd = "Atone",
            ---@module "atone"
            ---@type AtoneConfig
            opts = {},
        },
        -- WhichKey...
        {
            "folke/which-key.nvim",
            event = "VeryLazy",
            keys = {
                {
                    "<leader>?",
                    function()
                        require("which-key").show({ global = false })
                    end,
                    desc = "Buffer Local Keymaps (which-key)",
                },
            },
        },
        -- OrgMode...
        {
            'xheisenbugx/org.nvim',
            main = 'org',
            lazy = false,
        },
        -- Visual enhancements
        {
            "neanias/everforest-nvim",
            version = false,
            lazy = false,
            priority = 1, -- make sure to load this before all the other start plugins
            -- Optional; default configuration will be used if setup isn't called.
            config = function()
                require("everforest").setup({
                    -- Your config here
                })
            end,
        },
        {
            'nvim-lualine/lualine.nvim',
            dependencies = { 'nvim-tree/nvim-web-devicons', 'letieu/harpoon-lualine', opt = true }
        },
        {
            "lukas-reineke/indent-blankline.nvim",
            main = "ibl",
            ---@module "ibl"
            ---@type ibl.config
            opts = {},
        },
        {'xiyaowong/transparent.nvim', lazy=false},
        {'lewis6991/gitsigns.nvim'},
        {'nvim-tree/nvim-web-devicons'},
    },


    -- Configure any other settings here. See the documentation for more details.
    -- colorscheme that will be used when installing plugins.
    install = { colorscheme = { "habamax" } },
    -- automatically check for plugin updates
    checker = { enabled = false },
})
