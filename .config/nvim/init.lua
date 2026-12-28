-- Keybinds
vim.g.mapleader = " "
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")
vim.keymap.set('n', 'k', vim.diagnostic.open_float, { desc = 'Show line diagnostics' })
vim.keymap.set("n", "<Tab>", "za", { desc = "Toggle fold" })
vim.keymap.set("v", "<Tab>", "zf", { desc = "Create fold" })
vim.keymap.set({ "i", "n" }, "<S-Tab>", "zd", { desc = "Delete fold" })

-- Buffer local overrides
vim.api.nvim_create_autocmd('TermOpen', {
  callback = function()
      -- Terminal keybind overrides
      vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], { desc = "Exit Insert" })
  end,
})

-- Global options
vim.opt.foldcolumn       = "auto:1"
vim.wo.relativenumber    = true
vim.opt.winborder        = "rounded"
vim.opt.number           = true
vim.opt.guicursor        = ""
vim.opt.expandtab        = true
vim.opt.softtabstop      = 4
vim.opt.tabstop          = 4
vim.opt.shiftwidth       = 4
vim.opt.smartindent      = true
vim.opt.autoindent       = true
vim.opt.wrap             = false
vim.opt.undofile         = true
vim.opt.undolevels       = 1000
vim.opt.signcolumn       = "yes" --?
vim.opt.undodir          = os.getenv("HOME") .. "/.vim/undodir"
vim.opt.swapfile         = false
vim.opt.incsearch        = true
vim.opt.ignorecase       = true -- for case insensitive searching
vim.opt.autoread         = true
vim.opt.listchars        = { tab = "┊ ", leadmultispace = "┊   " }
vim.opt.clipboard        = "unnamedplus"
vim.opt.termguicolors    = true

-- Custom functions
local show_special_chars = false
local function show_hide_special_chars()
    if show_special_chars == true then
        show_special_chars = false
        vim.opt.cursorline = true
        vim.opt.list = true
        vim.cmd("set list")
    else
        show_special_chars = true
        vim.opt.cursorline = false
        vim.opt.list = false
        vim.cmd("set nolist")
    end
end
vim.keymap.set("n", "<leader>tc", show_hide_special_chars, { desc = "Show special characters" })

function _G.MyFoldText()
    return "✂️ |- " .. vim.fn.getline(vim.v.foldstart) .. " -| ✂️"
end

vim.opt.foldtext = 'v:lua.MyFoldText()'

-- Plugins
vim.pack.add({
    {
        src     = "https://github.com/blazkowolf/gruber-darker.nvim" ,
        version = "main"
    },
    {
        src     = "https://github.com/wtfox/luna.nvim",
        version = "main"
    },
    {
        src     = "https://github.com/neovim/nvim-lspconfig",
        version = "master"
    },
    {
        src     = "https://github.com/nvim-treesitter/nvim-treesitter",
        version = "main"
    },
    {
        src = 'https://github.com/saghen/blink.lib',
    },
    {
        src = 'https://github.com/saghen/blink.cmp'
    },
    {
        src     = "https://github.com/mason-org/mason.nvim",
        version = "main"
    },
    {
        src     = "https://github.com/mason-org/mason-lspconfig.nvim",
        version = "main"
    },
    {
        src     = "https://github.com/stevearc/oil.nvim",
        version = "master"
    },
    {
        src     = "https://github.com/folke/snacks.nvim",
        version = "main"
    },
    {
        src     = "https://github.com/folke/which-key.nvim",
        version = "main"
    },
    {
        src     = "https://github.com/nvim-lualine/lualine.nvim",
        version = "master"
    },
    {
        src     = "https://github.com/cbochs/grapple.nvim",
        version = "main"
    },
    {
        src     = "https://github.com/XXiaoA/atone.nvim",
        version = "main"
    },
    {
        src     = "https://github.com/lewis6991/gitsigns.nvim",
        version = "main"
    },
    {
        src     = "https://github.com/nvim-tree/nvim-web-devicons",
        version = "master"
    },
    {
        src     = "https://github.com/obsidian-nvim/obsidian.nvim",
        version = "main"
    },
})

require "plugin" -- plugin.lua sets plugin configuration
