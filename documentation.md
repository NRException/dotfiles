## Notes on learning nvim
The following notes are compiled and updated as I learn Neovim further.
These notes contain helpful commands or useful functionality I discover

## BangBang / Command mode
This command when run from normal mode can run a shell command chain and put the output into your
neovim buffer. Especially great when combined with curl / sed / awk
```bash
!! (command) - Inputs the output of a command to the buffer replacing the current line
!!r (command) - As above but inputs below the current line
```
## Compiling in the editor
Neovim can run your compiler and produce the output in a temporary window for you.
Meant for compiling, the compiler prefix must be set (makeprg), see :help makeprg / :help make
Simply run this when makeprg is configured
```bash
:make
```
## Marks
Neovim can store marks in registers which act as handy bookmarks in your files,
simply use `'` to access them, and <m>(register) to create a mark 
```bash
' - Mark menus
m<register> - Create mark
```
