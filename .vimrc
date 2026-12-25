set nocompatible
scriptencoding utf-8
set encoding=utf-8
" Do not source configuration from the current working directory.
set noexrc
filetype plugin indent on

set history=100
set background=dark
colorscheme ron
syntax on
set laststatus=2 ruler number nowrap
set novisualbell noerrorbells
set incsearch hlsearch

" Store recovery files outside projects. // includes the full path in filenames.
function! s:StateDir(name) abort
  let dir = expand('~/.vimbackup/') . a:name
  if !isdirectory(dir)
    silent! call mkdir(dir, 'p', 0700)
  endif
  return filewritable(dir) == 2 && getfperm(dir) ==# 'rwx------'
endfunction

set nobackup writebackup
if s:StateDir('backup')
  set backupdir=~/.vimbackup/backup//
endif
if s:StateDir('swap')
  set directory=~/.vimbackup/swap//
endif
if has('persistent_undo') && s:StateDir('undo')
  set undodir=~/.vimbackup/undo// undofile
  augroup DotfilesUndo
    autocmd!
    autocmd BufReadPost,BufNewFile /tmp/*,/private/tmp/*,/var/tmp/*,/private/var/tmp/* setlocal noundofile
    " macOS exposes /private/var through /var.
    if !empty($TMPDIR)
      let s:tmpdir = simplify(resolve($TMPDIR) . '/')
      autocmd BufReadPost,BufNewFile * if stridx(resolve(expand('<afile>:p')), s:tmpdir) == 0 | setlocal noundofile | endif
    endif
  augroup END
endif

" Default to two spaces. Use the shift width when inserting a soft tab.
set smarttab expandtab shiftwidth=2 softtabstop=-1 tabstop=2
set list
set listchars=tab:»·,trail:·,extends:>,precedes:<,nbsp:% " show tabs and trailing

" Complete the common prefix first, then cycle through matches.
set wildmode=longest:full,list:full
set wildmenu

function! s:TrimWhiteSpace() abort
  let view = winsaveview()
  try
    silent keepjumps keeppatterns %s/\s\+$//e
  finally
    call winrestview(view)
  endtry
endfunction

augroup DotfilesEditing
  autocmd!
  " Run after filetype plugins have set their own comment defaults.
  autocmd FileType * setlocal formatoptions-=c formatoptions-=r formatoptions-=o
  autocmd FileType java setlocal expandtab shiftwidth=4 softtabstop=4 tabstop=4
  autocmd FileType javascript,javascriptreact,typescript,typescriptreact,elixir,json,yaml,xml,sh,zsh
        \ setlocal expandtab shiftwidth=2 softtabstop=2 tabstop=2
  " Make recipes require a literal tab.
  autocmd FileType make setlocal noexpandtab shiftwidth=8 softtabstop=0 tabstop=8
  autocmd BufWritePre *.{c,h,cpp,ino,java,php,js,html} call <SID>TrimWhiteSpace()
  autocmd BufNewFile,BufRead *.ino setlocal filetype=cpp
augroup END

set selectmode=mouse mouse=a
if exists('+ttymouse')
  let &ttymouse = has('mouse_sgr') ? 'sgr' : 'xterm2'
endif

" Keep the standard Ctrl shortcuts and search motions available.
nnoremap <silent> <F5> :<C-U>tabprevious<CR>
nnoremap <silent> <F6> :<C-U>tabnext<CR>
nnoremap <silent> <F7> :<C-U>bnext<CR>
nnoremap <silent> <F8> :<C-U>bprevious<CR>
nnoremap <silent> <Space>t :<C-U>tabnew<CR>
nnoremap <silent> <Space>q :<C-U>quit<CR>
nnoremap <silent> <Space>e :<C-U>tab split<CR>
nnoremap <Space>d :<C-U>edit <C-R>=fnameescape(expand('%:p:h'))<CR>/

" Dragvisuals uses recursive mappings for its temporary line and block commands.
xmap <expr> H DVB_Drag('left')
xmap <expr> L DVB_Drag('right')
xmap <expr> J DVB_Drag('down')
xmap <expr> K DVB_Drag('up')
xmap <expr> D DVB_Duplicate()
