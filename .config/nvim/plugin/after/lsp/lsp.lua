-- Reserve a space in the gutter
vim.opt.signcolumn = 'yes'

-- Change how diagnostics are displayed... https://github.com/neovim/nvim-lspconfig/wiki/UI-Customization
vim.diagnostic.config({
    virtual_lines = false,
    signs = true,
    underline = true,
    update_in_insert = true,
    severity_sort = true,
})

vim.keymap.set('n', 'gK', function()
  local new_config = not vim.diagnostic.config().virtual_lines
  vim.diagnostic.config({ virtual_lines = new_config })
end, { desc = 'Toggle virtual_lines' })

-- Mason Config...
require('mason').setup({})
require('mason-lspconfig').setup({})

-- Attach LSP if one is available.
vim.api.nvim_create_autocmd('LspAttach', {
  desc = 'LSP actions',
  callback = function(event)
        local opts = {buffer = event.buf}
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        client.server_capabilities.semanticTokensProvider = nil -- Disables semantic highlighting on successful LSP attach

        vim.keymap.set('n', 'K', '<cmd>lua vim.lsp.buf.hover()<cr>', {desc = "Open diagnostic info", buffer = event.buf} )
        vim.keymap.set('n', 'gd', '<cmd>lua vim.lsp.buf.definition()<cr>', {desc = "Go to definition", buffer = event.buf})
        vim.keymap.set('n', 'gD', '<cmd>lua vim.lsp.buf.declaration()<cr>', {desc = "Go to declaration", buffer = event.buf})
        vim.keymap.set('n', 'gi', '<cmd>lua vim.lsp.buf.implementation()<cr>', {desc = "Go to implementation", buffer = event.buf})
        vim.keymap.set('n', 'go', '<cmd>lua vim.lsp.buf.type_definition()<cr>', {desc = "Go to type definition", buffer = event.buf})
        vim.keymap.set('n', 'gr', '<cmd>Telescope lsp_references<cr>', {desc = "Go to references", buffer = event.buf})
        vim.keymap.set('n', 'gs', '<cmd>lua vim.lsp.buf.signature_help()<cr>', {desc = "Get signature help", buffer = event.buf})
        vim.keymap.set("n", "<leader>d", '<cmd>lua vim.diagnostic.open_float()<CR>', { desc = "Show diagnostics" })
        vim.keymap.set('n', '<F2>', '<cmd>lua vim.lsp.buf.rename()<cr>', {desc = "Rename Reference", buffer = event.buf})
        vim.keymap.set({'n', 'x'}, '<F3>', '<cmd>lua vim.lsp.buf.format({async = true})<cr>', {desc = "Format buffer", buffer = event.buf})
        vim.keymap.set('n', '<F4>', '<cmd>lua vim.lsp.buf.code_action()<cr>', {desc = "Code action", buffer = event.buf})
  end,
})

-- LSP global overrides... For borders mostly...
local border = "single"
local orig_util_open_floating_preview = vim.lsp.util.open_floating_preview
function vim.lsp.util.open_floating_preview(contents, syntax, opts, ...)
    opts = opts or {}
    opts.border = opts.border or border
    return orig_util_open_floating_preview(contents, syntax, opts, ...)
end
