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
vim.diagnostic.config({
    underline = true,
    severity_sort = true,
    update_in_insert = false,
    virtual_text = false,
    float = {
        border = 'rounded', -- 'single', 'double', 'rounded', etc.
        header = 'Diagnostics',
        scope = 'cursor', -- 'cursor' or 'line'
    },
})

-- Mason (LSP Plugin manager with lsp defaults)
require "mason".setup({})
require "mason-lspconfig".setup({
    automatic_enable = true,
    automatic_install = true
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

-- Snacks (fzfinder)
require 'snacks'.setup({

})
vim.keymap.set("n", "<leader>fr", function() Snacks.picker.recent() end, { desc = "Recent" })
vim.keymap.set("n", "<leader>fi", function() Snacks.picker.grep() end, { desc = "Inside (grep)" })
vim.keymap.set("n", "<leader>fp", function() Snacks.picker.projects() end, { desc = "Projects" })
vim.keymap.set("n", "<leader>fg", function() Snacks.picker.git_files() end, { desc = "Git Files" })
vim.keymap.set("n", "<leader>ff", function() Snacks.picker.files() end, { desc = "Files" })
vim.keymap.set("n", "gd", function() Snacks.picker.lsp_definitions() end, { desc = "Goto Definitions" })
vim.keymap.set("n", "gD", function() Snacks.picker.lsp_declarations() end, { desc = "Goto Declarations" })
vim.keymap.set("n", "gr", function() Snacks.picker.lsp_references() end, { desc = "Goto References" })
vim.keymap.set("n", "gi", function() Snacks.picker.lsp_implementations() end, { desc = "Goto Implementation" })

-- Whichkey
require "which-key".setup({
    delay_ms = 200
})
require "which-key".add({
    { "<leader>b", desc = "Oil", icon = '⛽' },
    { "<leader>g", group = "Grapple", icon = '🪝' },
    { "<leader>o", group = "Obsidian", icon = '🔮' },
    { "<leader>t", group = "Toggles", icon = '🎚️' },
    { "<leader>f", group = "Snacks (Fuzzy)", icon = '🍿' },
    { "<leader>u", desc = "Atone (Undo)", icon = '↩️' },
    { "<leader>?", desc = "Buffer Local", icon = 'ℹ️' },
})
vim.keymap.set("n", "<leader>?", function() require("which-key").show({ global = false }) end, { desc = "Buffer Local" })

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
require "atone".setup({})
vim.keymap.set('n', '<leader>u', ":Atone<CR>", { desc = "atone (undo)", silent = true })

-- Markdown renderer
require('render-markdown').setup({
    icons = "nvim-web-devicons",
})

-- Obsidian
require "obsidian".setup({
    anti_conceal = {
        enabled = true,
    },
    ui = {
        enable = false, --render-markdown supersedes
    },
    legacy_commands = false, -- this will be removed in 4.0.0
    open_notes_in = "hsplit",
    workspaces = {
        {
            name = "Work",
            path = "~/vaults/work"
        },
        {
            name = "Personal",
            path = "~/vaults/personal"
        },
    },
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "markdown",
    callback = function()
        vim.opt_local.conceallevel = 2
        vim.opt_local.concealcursor = ""
        vim.opt.winborder = "rounded"
        vim.opt.winhighlight = ""
    end,
})

vim.keymap.set('n', '<leader>on', function()
    vim.ui.input({ prompt = "Enter note name: " }, function(input)
        if input then
            vim.cmd(":Obsidian new " .. input)
        end
    end)
end,  {desc = "New note"})
vim.keymap.set('n', '<leader>od', ":Obsidian dailies<CR>", {desc = "Dailies"})
vim.keymap.set('n', '<leader>ofi', ":Obsidian search<CR>", {desc = "Find Inside"})
vim.keymap.set('n', '<leader>oft', ":Obsidian tags<CR>", {desc = "Find Tags"})
vim.keymap.set('n', '<leader>ow', ":Obsidian workspace<CR>", {desc = "Workspace"})
vim.keymap.set('n', '<leader>ot', ":Obsidian today<CR>", {desc = "Today"})
