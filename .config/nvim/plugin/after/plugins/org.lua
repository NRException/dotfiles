-- Setup orgmode
require('org').setup({
  org_directory = '~/org',
  agenda_files = '~/org',
  default_notes_file = '~/org/refile.org',
  capture = {
      templates = {
          t = {description="Generic Task Todo", template="* TODO %?\n %U\n %a", target="~/org/generic.org"},
          w = {description="Work Todo", template="* TODO %?\n :work: %U\n", target="~/org/work.org",headline="Work:"}
      },
      window = "float",
  },
  agenda = {
      window = "float",
  },
})

vim.api.nvim_set_hl(0, "FloatBorder", { bg = "NONE" })
