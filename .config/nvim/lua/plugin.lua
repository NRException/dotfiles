-- Luna (theme) config (and hlgroup overrides)
require "luna".setup({
    transparent = false,
    accent = 0.7,
    plugins = {
        all = true,
        auto = true,
    },
})
vim.cmd.colorscheme("luna")
vim.api.nvim_set_hl(0, "LineNr", { fg = "#E19067" })
vim.api.nvim_set_hl(0, "LineNrAbove", { link = "comment" })
vim.api.nvim_set_hl(0, "LineNrBelow", { link = "comment" })

-- Treesitter config
require "nvim-treesitter".setup({
    sync_install = true,
    auto_install = true
})

-- LSP Configuration (mason-lspconfig does all of this for you mostly)
-- require "nvim-lspconfig".setup({}) this is deprecated for the below
-- vim.lsp.enable()
--vim.lsp.config = {}

-- Mason (LSP Plugin manager with lsp defaults)
require "mason".setup({})
require "mason-lspconfig".setup({
    automatic_enable = true,
    automatic_install = true
})

-- technically not part of mason, but this formats buffers when saving
vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("lsp", { clear = true }),
    callback = function(args)
        vim.api.nvim_create_autocmd("BufWritePre", {
            buffer = args.buf,
            callback = function()
                vim.lsp.buf.format { async = false, id = args.data.client_id }
            end,
        })
    end
})

-- Blink cmp (autocomplete)
local cmp = require('blink.cmp')
cmp.build():pwait()
cmp.setup({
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
            auto_show = false,
            window = {
                border = "rounded",
                -- winhighlight = "Normal:Normal,FloatBorder:FloatBorder,CursorLine:BlinkCmpDocCursorLine,Search:None",
            },
        },
    },

    fuzzy = { implementation = "lua" }
})

-- Oil.nvim (Netrw replacement)
require "oil".setup({
    default_file_explorer = true,
    columns = {
        "icon",
        "size"
    },
    view_options = { show_hidden = true },
})
vim.keymap.set("n", "<leader>b", ":Oil<CR>")

-- Television.nvim (Telescope alternative)
local h = require('tv').handlers
require "tv".setup({
    channels = {
        files = {
            keybinding = '<leader>ff',
            handlers = {
                ['<CR>'] = h.open_as_files,      -- default: open selected files
                ['<C-q>'] = h.send_to_quickfix,  -- send to quickfix list
                ['<C-s>'] = h.open_in_split,     -- open in horizontal split
                ['<C-v>'] = h.open_in_vsplit,    -- open in vertical split
                ['<C-y>'] = h.copy_to_clipboard, -- copy paths to clipboard
            },
        },
        text = {
            keybinding = '<leader>fi',
            handlers = {
                ['<CR>'] = h.open_as_files,      -- default: open selected files
                ['<C-q>'] = h.send_to_quickfix,  -- send to quickfix list
                ['<C-s>'] = h.open_in_split,     -- open in horizontal split
                ['<C-v>'] = h.open_in_vsplit,    -- open in vertical split
                ['<C-y>'] = h.copy_to_clipboard, -- copy paths to clipboard
            },
        },
    }
})

-- Whichkey
require "which-key".add({
    { "<leader>g", group = "Grapple", icon = '🪝' },
    { "<leader>o", group = "Org", icon = '🗂️' },
    { "<leader>t", group = "Toggles" },
    { "<leader>f", group = "TV Fuzzy", icon = '📺' },
})

-- Lualine
require('lualine').setup {
    options = {
        icons_enabled = true,
        theme = 'auto',
        component_separators = { left = '', right = '' },
        section_separators = { left = '', right = '' },
        disabled_filetypes = {
            statusline = {},
            winbar = {},
        },
        ignore_focus = {},
        always_divide_middle = true,
        always_show_tabline = true,
        globalstatus = false,
        refresh = {
            statusline = 1000,
            tabline = 1000,
            winbar = 1000,
            refresh_time = 16, -- ~60fps
            events = {
                'WinEnter',
                'BufEnter',
                'BufWritePost',
                'SessionLoadPost',
                'FileChangedShellPost',
                'VimResized',
                'Filetype',
                'CursorMoved',
                'CursorMovedI',
                'ModeChanged',
            },
        }
    },
    sections = {
        lualine_a = { 'mode' },
        lualine_b = { 'branch', 'diff', 'diagnostics' },
        lualine_c = { {
            'filename',
            file_status = true,
            path = 3,
            shorting_target = 70,
            symbols = {
                modified = '[+]',      -- Text to show when the file is modified.
                readonly = '[-]',      -- Text to show when the file is non-modifiable or readonly.
                unnamed = '[No Name]', -- Text to show for unnamed buffers.
                newfile = '[New]',     -- Text to show for newly created file before first write
            },
        },

        },
        lualine_x = {
            'encoding',

            {
                'grapple',
            },

            'filetype', 'lsp_status' },
        lualine_y = { 'progress' },
        lualine_z = { 'location' }
    },
    inactive_sections = {
        lualine_a = {},
        lualine_b = {},
        lualine_c = { 'filename' },
        lualine_x = { 'location' },
        lualine_y = {},
        lualine_z = {}
    },
    tabline = {},
    winbar = {},
    inactive_winbar = {},
    extensions = {}
}

-- Harpoon 2 alternative (grapple)
require "grapple".setup({})
vim.keymap.set("n", "<leader>ga", require("grapple").toggle, { desc = "Mark add" })
vim.keymap.set("n", "<leader>gm", require("grapple").toggle_tags, { desc = "Mark menu" })
vim.keymap.set("n", "<M-1>", ":Grapple select index=1<cr>", { desc = "Grapple 1" })
vim.keymap.set("n", "<M-2>", ":Grapple select index=2<cr>", { desc = "Grapple 2" })
vim.keymap.set("n", "<M-3>", ":Grapple select index=3<cr>", { desc = "Grapple 3" })
vim.keymap.set("n", "<M-4>", ":Grapple select index=4<cr>", { desc = "Grapple 4" })
vim.keymap.set("n", "<M-5>", ":Grapple select index=5<cr>", { desc = "Grapple 5" })

-- Atone undotree alternative
require("atone").setup({})
vim.keymap.set('n', '<leader>u', ":Atone<CR>", { desc = "atone (undo)", silent = true })

-- Orgmode
require "org".setup({
    org_directory = '~/org',
    agenda_files = '~/org',
    default_notes_file = '~/org/refile.org',
    -- https://orgmode.org/manual/Template-expansion.html
    capture = {
        templates = {
            t = { description = "Todo (General)", template = "* TODO %^{Title} :work:todo:\nDEADLINE:%^t\n:PROPERTIES:\n:FILE: %F\n:DATE: %U\n:END:\n\n%?\n\n", target = "~/org/notes.org", headline = "Captures:" },
            d = { description = "Todo (Deadline)", template = "* TODO %^{Title} :work:todo:\n:PROPERTIES:\n:FILE: %F\n:DATE: %U\n:END:\n\n%?\n\n", target = "~/org/notes.org", headline = "Captures:" },
            n = { description = "Note (General)", template = "* %^{Title} :work:todo:\n:PROPERTIES:\n:FILE: %F\n:DATE: %U\n:END:\n\n%?\n\n", target = "~/org/notes.org", headline = "Captures:" },
        },
        window = "float",
    },
    agenda = {
        window = "float",
    },
})
