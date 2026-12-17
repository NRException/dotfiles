require('org').setup({
  org_directory = '~/org',
  agenda_files = '~/org',
  default_notes_file = '~/org/refile.org',
  -- https://orgmode.org/manual/Template-expansion.html
  capture = {
      templates = {
          w = {description = "Work"},
          wt = {description="Todo (Deadline)", template="* TODO %^{Title} :work:todo:\nDEADLINE:%^t\n:PROPERTIES:\n:FILE: %F\n:DATE: %U\n:END:\n\n%?\n\n", target="~/org/work.org",headline="Work:"},
          wn = {description="Note", template="* %^{Title} :work:note:\n:PROPERTIES:\n:FILE: %F\n:DATE: %U\n:END:\n\n%?\n\n", target="~/org/work.org",headline="Work:"},
          p = {description = "Personal"},
          pt = {description="Todo (Deadline)", template="* TODO %^{Title} :personal:todo:\nDEADLINE:%^t\n:PROPERTIES:\n:FILE: %F\n:DATE: %U\n:END:\n\n%?\n\n", target="~/org/personal.org",headline="Personal:"},
          pn = {description="Note", template="* %^{Title} :personal:note:\n:PROPERTIES:\n:FILE: %F\n:DATE: %U\n:END:\n\n%?\n\n", target="~/org/personal.org",headline="Personal:"},
      },
      window = "float",
  },
  agenda = {
      window = "float",
  },
})

vim.api.nvim_set_hl(0, "FloatBorder", { bg = "NONE" })
