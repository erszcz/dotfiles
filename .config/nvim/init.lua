--.
--' Plugins (vim.pack)
--
-- Revisions are pinned in nvim-pack-lock.json, next to this file.
-- Update with `:lua vim.pack.update()`, review, `:write` to confirm,
-- then run `make vim-lock` in the dotfiles repo to save the new revisions.

local augroup = vim.api.nvim_create_augroup('dotfiles', { clear = true })

local function au(event, pattern, action)
  local opts = { group = augroup, pattern = pattern }
  opts[type(action) == 'function' and 'callback' or 'command'] = action
  vim.api.nvim_create_autocmd(event, opts)
end

-- Tree-sitter parsers have to match the plugin version.
-- This has to be defined before the first vim.pack.add().
au('PackChanged', '*', function(ev)
  if ev.data.spec.name == 'nvim-treesitter' and ev.data.kind == 'update' then
    if not ev.data.active then vim.cmd.packadd('nvim-treesitter') end
    require('nvim-treesitter').update():wait(300000)
  end
end)

local function gh(repo) return 'https://github.com/' .. repo end

vim.pack.add({
  gh 'Julian/lean.nvim',
  gh 'MarcWeber/vim-addon-mw-utils', -- needed by vim-snipmate
  gh 'bkad/CamelCaseMotion',
  gh 'cespare/vim-toml',
  gh 'chrisbra/unicode.vim',
  gh 'dart-lang/dart-vim-plugin',
  gh 'ekalinin/Dockerfile.vim',
  gh 'elixir-tools/elixir-tools.nvim',
  gh 'ervandew/supertab',
  gh 'flazz/vim-colorschemes',
  gh 'folke/tokyonight.nvim',
  gh 'garbas/vim-snipmate',
  gh 'gbprod/yanky.nvim',
  gh 'gleam-lang/gleam.vim',
  gh 'hashivim/vim-terraform',
  gh 'honza/vim-snippets',
  gh 'hrsh7th/cmp-buffer',
  gh 'hrsh7th/cmp-nvim-lsp',
  gh 'hrsh7th/nvim-cmp',
  gh 'isovector/cornelis',
  gh 'kana/vim-textobj-user', -- needed by cornelis
  gh 'lambdatoast/elm.vim',
  gh 'mattn/emmet-vim',
  gh 'mfussenegger/nvim-fzy',
  gh 'mfussenegger/nvim-qwahl',
  gh 'mzlogin/vim-markdown-toc',
  gh 'neovimhaskell/nvim-hs.vim', -- needed by cornelis
  gh 'nvim-lua/plenary.nvim',
  gh 'nvim-treesitter/nvim-treesitter',
  gh 'purescript-contrib/purescript-vim',
  gh 'rust-lang/rust.vim',
  gh 'sbdchd/neoformat',
  gh 'scheakur/vim-scheakur',
  gh 'scrooloose/nerdcommenter',
  gh 'scrooloose/nerdtree',
  gh 'severin-lemaignan/vim-minimap',
  gh 'tomtom/tlib_vim', -- needed by vim-snipmate
  gh 'tpope/vim-surround',
  gh 'vim-erlang/vim-erlang-omnicomplete',
  gh 'vim-ruby/vim-ruby',
  gh 'vim-scripts/xterm16.vim',
}, { confirm = false })

--.
--' Extra filetype support
--

vim.filetype.add({
  extension = {
    md = 'markdown',
    ooc = 'ooc',
    vala = 'vala',
    vapi = 'vala',
    xrl = 'erlang',
    yrl = 'erlang',
  },
  filename = {
    ['Vagrantfile'] = 'ruby',
    ['app.config'] = 'erlang',
    ['escalus.config'] = 'erlang',
    ['rebar.config'] = 'erlang',
    ['reltool.config'] = 'erlang',
    ['sys.config'] = 'erlang',
    ['tsung.dump'] = 'xml',
  },
  pattern = {
    ['.*/ejabberd_tests/.*%.config'] = 'erlang',
    ['.*/ejabberd_tests/.*%.spec'] = 'erlang',
    ['.*%.app%.config'] = 'erlang',
    ['.*%.sys%.config'] = 'erlang',
    ['rebar%..*%.config'] = 'erlang',
    -- Treat Epistle files as Markdown by default
    ['${HOME}/Dropbox/epistle/.*%.txt'] = 'markdown',
  },
})

au('BufRead', { '*.vala', '*.vapi' }, function()
  vim.opt_local.errorformat = [[%f:%l.%c-%[%^:]%#: %t%[%^:]%#: %m]]
end)
au({ 'BufRead', 'BufNewFile' }, 'tsung.dump', 'setlocal wrap')
au({ 'BufRead', 'BufNewFile' }, '*.md', 'setlocal textwidth=74')

--.
--' Predefined macros/variables
--

-- reStructuredText/AsciiDoc header/title macro
vim.fn.setreg('h', 'yypVr')

-- Erlang function spec
vim.fn.setreg('s', vim.keycode('0v$<Left>yI<CR><Up>-spec <Esc>p'))

-- ask about changing each Erlang string from here to the end of file
-- to a binary
vim.fn.setreg('b', [[:.,$s/\([^<]\{1,2\}\)"\(\S\{-\}\)"\([^>]\{1,2\}\)/\1<<"\2">>\3/gec]])

-- Personal information used in snippet expansion
vim.g.author    = 'Radosław Szymczyszyn'
vim.g.copyright = 'Radosław Szymczyszyn'
vim.g.email_esl = 'radoslaw.szymczyszyn@erlang-solutions.com'
vim.g.email     = 'lavrin@gmail.com'

--.
--' Options
--

-- Prevent the cursor from changing to a vertical bar in insert mode
vim.o.guicursor = ''

-- Smart search
-- expression is lowercase? match any case hits
-- expression is mixed case? find exact matches
vim.o.ignorecase = true
vim.o.smartcase = true

vim.o.number = true
vim.o.wrap = false
vim.o.foldcolumn = '2'
vim.o.expandtab = true

-- Backups, swap files, persistent undo
vim.o.backup = true
vim.o.backupdir = vim.env.HOME .. '/.vim/backupdir'
vim.o.directory = vim.env.HOME .. '/.vim/swapdir'
vim.o.undofile = true
vim.o.undodir = vim.env.HOME .. '/.vim/undodir'

-- Statusline with filename, buffer info, ruler
vim.o.statusline = [[%<%f %h%m%r%q%=%-14.(%l,%c%V%) %P]]

-- Sane (Bash-like) filename completion style
vim.o.wildmode = 'list:longest'

-- Insert mode completion - see nvim-cmp
vim.o.completeopt = 'menu,menuone,noselect'

-- Use per project config (.nvim.lua, .nvimrc or .exrc) and make it secure
vim.o.exrc = true
vim.o.secure = true

vim.cmd.colorscheme('tokyonight')

--.
--' Abbreviations and digraphs
--

vim.cmd [[
  " Autoclose C-style block comments
  iabbr /* /* */<Esc>2hi

  " Autocorrect often misspelled commands/words
  iabbr improt import
  cabbr Q q
  cabbr W w
  cabbr WQ wq
  cabbr Wq wq
  cabbr Ed ed
  cabbr Qall qall
  cabbr Wqall wqall
  cabbr E Explore
  cabbr B b

  " Use :ln, :lp for navigating the location list
  cabbr ln lnext
  cabbr lp lprevious

  digraph ll 955  " GREEK SMALL LETTER LAMBDA
  digraph NN 8469 " DOUBLE-STRUCK CAPITAL N for Naturals
  digraph ~= 8771 " ASYMPTOTICALLY EQUAL TO
  digraph ~< 8818 " LESS-THAN OR EQUIVALENT TO
]]

--.
--' Mappings
--

local map = vim.keymap.set

-- Paste mode toggle
map('', '<Leader>p', function()
  vim.o.paste = not vim.o.paste
  print('Paste mode: ' .. (vim.o.paste and 'on' or 'off'))
end)

-- Make hotkey (good for markup previews)
map('', '<Leader>m', ':make<CR>')

-- Copy to global clipboard not just yank into buffer
map('', '<Leader>y', vim.fn.has('mac') == 1 and '"+y' or '"*y')

map('', '<Leader>ev', ':split $MYVIMRC<CR>')
map('', '<Leader>sv', ':source $MYVIMRC<CR>')

-- erlang: export type
map('n', '<Leader>e', 'wwviwy0o-export_type([<Esc>pa/0]).<Esc>0', { remap = true })

--.
--' Autocommands
--

-- Elixir autoformatting
au('BufWritePost', { '*.ex', '*.exs' }, "call system('mix format') | edit")

-- Turn off reindenting on typing closing parens, brackets and curlies
-- Erlang default is: indentkeys=0{,0},:,0#,!^F,o,O,e,=after,=end,=catch,=),=],=}
au('FileType', 'erlang', 'setlocal indentkeys=0{,0},0#,!^F,o,O,e,=after,=end,=catch')
-- Python default is: indentkeys=0{,0},:,!^F,o,O,e,<:>,=elif,=except
au('FileType', 'python', 'setlocal indentkeys=0{,0},!^F,o,O,e,=elif,=except')

-- When editing markdown, treat : and - as parts of a word
-- Default is:        iskeyword=@,48-57,_,192-255,$,.
au('FileType', 'markdown', 'setlocal iskeyword=@,48-57,_,192-255,$,.,-,:')

-- Indentation rules
au('FileType', 'html', 'setlocal sts=2 sw=2 ts=2 et')
au('FileType', 'erlang', 'setlocal sw=4 ts=4 sts=4 et')

--.
--' Sessions
--

vim.cmd [[
  " Autosave session if it was intentionally loaded
  function! AutoSaveSession()
    if exists("t:sessionfileloaded")
        call SaveSession()
    endif
  endfunction

  " Save session
  function! SaveSession()
    let l:sessiondir = getcwd()
    let t:sessionfile = l:sessiondir . "/session.vim"
    if filewritable(l:sessiondir)
      exe "mksession! " . t:sessionfile
      echom "Session file " . t:sessionfile . " written."
    endif
  endfunction

  " Load session into the current tab
  function! LoadSession()
    let t:sessionfile = getcwd() . "/session.vim"
    if filereadable(t:sessionfile)
      exe 'source ' t:sessionfile
      let t:sessionfileloaded = 1
    else
      echo "No session loaded."
    endif
  endfunction

  " Check whether there's a session in the current project directory
  function! CheckForSession()
    let t:sessionfile = getcwd() . '/session.vim'
    if filereadable(t:sessionfile)
      echom "Session file " . t:sessionfile . " exists."
    endif
  endfunction
]]

map('n', '<Leader>s', ':call SaveSession()<CR>')
map('n', '<Leader>l', ':call LoadSession()<CR>')
au('VimLeave', '*', 'call AutoSaveSession()')
au('VimEnter', '*', 'call CheckForSession()')

--.
--' Diagnostics and LSP
--

vim.diagnostic.config({ virtual_text = false, virtual_lines = true })

-- Elixir with Dexter LS
vim.lsp.config('dexter', {
  cmd = { 'dexter', 'lsp' },
  root_markers = { '.dexter.db', '.git', 'mix.exs' },
  filetypes = { 'elixir', 'eelixir', 'heex' },
  init_options = {
    followDelegates = true,  -- jump through defdelegate to the target function
    -- stdlibPath = "",      -- override Elixir stdlib path (auto-detected)
    -- debug = false,        -- verbose logging to stderr (view with :LspLog)
  },
})
vim.lsp.enable('dexter')

-- K (hover) is mapped by Neovim itself when a language server attaches
au('LspAttach', '*', function(ev)
  map('n', 'gd', vim.lsp.buf.definition, { buffer = ev.buf })
end)

--.
--' Plugin configuration
--

---- fzy
local fzy = require('fzy')

-- Fuzzy select from buffers ordered by time last used
vim.api.nvim_create_user_command('ErszczFzyBuffers', function()
  local lines = vim.api.nvim_exec2('ls t', { output = true }).output
  vim.ui.select(vim.split(lines, '\n'), { prompt = 'Buffer: ' }, function(selected)
    local bufnr = selected and tonumber(selected:match('^%s*(%d+)%s'))
    if bufnr then
      vim.api.nvim_set_current_buf(bufnr)
    elseif selected then
      print('Could not extract buffer number.')
    end
  end)
end, {})

map('n', '<Leader>ff', function() fzy.execute('fd', fzy.sinks.edit_file) end)
map('n', '<Leader>fg', function() fzy.execute('git ls-files', fzy.sinks.edit_file) end)
map('n', '<Leader>fl', function()
  fzy.execute('rg --no-heading --trim -nH .', fzy.sinks.edit_live_grep)
end)
map('n', '<Leader>fb', '<Cmd>ErszczFzyBuffers<CR>')
map('n', '<Leader>ft', function() require('qwahl').lsp_tags() end)

---- nvim-treesitter - highlighting and indent for Elixir
require('nvim-treesitter').install({ 'elixir' })  -- async; needs the tree-sitter CLI and a C compiler

au('FileType', { 'elixir', 'eelixir', 'heex' }, function()
  vim.treesitter.start()  -- highlighting is Neovim's own now, not the plugin's
  vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"  -- experimental
end)

---- yanky - yank-ring for NeoVim
require('yanky').setup({
  ring = {
    history_length = 100,
    storage = 'shada',
    sync_with_numbered_registers = true,
    cancel_event = 'update',
    ignore_registers = { '_' },
    update_register_on_cycle = false,
  },
  system_clipboard = {
    sync_with_ring = true,
  },
})

map({ 'n', 'x' }, 'p', '<Plug>(YankyPutAfter)')
map({ 'n', 'x' }, 'P', '<Plug>(YankyPutBefore)')
map({ 'n', 'x' }, 'gp', '<Plug>(YankyGPutAfter)')
map({ 'n', 'x' }, 'gP', '<Plug>(YankyGPutBefore)')
map('n', '<C-p>', '<Plug>(YankyPreviousEntry)')
map('n', '<C-n>', '<Plug>(YankyNextEntry)')

---- Cornelis - agda-mode for NeoVim
vim.g.cornelis_use_global_binary = 1
vim.g.cornelis_split_location = 'bottom'

au({ 'BufRead', 'BufNewFile' }, '*.agda', function(ev)
  for lhs, cmd in pairs({
    ['<Leader>l'] = 'CornelisLoad',
    ['<Leader>r'] = 'CornelisRefine',
    ['<Leader>d'] = 'CornelisMakeCase',
    ['<Leader>,'] = 'CornelisTypeContext',
    ['<Leader>.'] = 'CornelisTypeContextInfer',
    ['<Leader>n'] = 'CornelisSolve',
    ['<Leader>a'] = 'CornelisAuto',
    ['gd']        = 'CornelisGoToDefinition',
    ['[/']        = 'CornelisPrevGoal',
    [']/']        = 'CornelisNextGoal',
    ['<C-A>']     = 'CornelisInc',
    ['<C-X>']     = 'CornelisDec',
  }) do
    map('n', lhs, ':' .. cmd .. '<CR>', { buffer = ev.buf })
  end
end)
au('BufWritePost', '*.agda', [[execute "normal! :CornelisLoad\<CR>"]])
au('BufReadPre', { '*.agda', '*.lagda*' }, function()
  if vim.fn.exists(':CornelisLoad') == 2 then vim.cmd('CornelisLoad') end
end)

---- SnipMate alternate keybinding
map({ 'i', 's' }, '<C-\\>', '<Plug>snipMateNextOrTrigger')

---- nerdcommenter
map({ '', 'i' }, '<C-c>', '<Leader>c<Space>', { remap = true })

---- CamelCaseMotion
map({ 'n', 'x', 'o' }, 'w', '<Plug>CamelCaseMotion_w', { silent = true })
map({ 'n', 'x', 'o' }, 'b', '<Plug>CamelCaseMotion_b', { silent = true })
map({ 'n', 'x', 'o' }, 'e', '<Plug>CamelCaseMotion_e', { silent = true })
map({ 'n', 'i' }, '<C-Left>', '<Plug>CamelCaseMotion_b', { silent = true })
map({ 'n', 'i' }, '<C-Right>', '<Plug>CamelCaseMotion_e', { silent = true })

---- surround: make b surround text with <<",">> in Erlang mode
au('FileType', 'erlang', [[let b:surround_98 = "<<\"\r\">>"]])

-- erlang/surround: make word an Erlang binary with one keybinding
map('n', '<Leader>B', 'viwSb', { remap = true })
map('v', '<Leader>B', 'Sb', { remap = true })

---- nvim-cmp: autocompletion
local cmp = require('cmp')

cmp.setup({
  mapping = {
    ['<C-d>'] = cmp.mapping.scroll_docs(-4),
    ['<C-f>'] = cmp.mapping.scroll_docs(4),
    ['<C-Space>'] = cmp.mapping.complete(),
    ['<C-e>'] = cmp.mapping.close(),
    ['<CR>'] = cmp.mapping({
      i = function(fallback)
        if cmp.visible() and cmp.get_active_entry() then
          cmp.confirm({ behavior = cmp.ConfirmBehavior.Replace, select = false })
        else
          fallback()
        end
      end,
      s = cmp.mapping.confirm({ select = true }),
      c = cmp.mapping.confirm({ behavior = cmp.ConfirmBehavior.Replace, select = true }),
    }),
  },
  sources = {
    --{ name = 'nvim_lsp' },
    { name = 'buffer' },
  },
})

---- supertab
vim.g.SuperTabCompleteCase = 'match'

--.
-- vim: foldmethod=marker foldmarker=--',--. ts=2 sts=2 sw=2 et
