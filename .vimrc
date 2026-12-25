scriptencoding utf-8
set encoding=utf-8
set nocompatible

filetype plugin indent on

" increase default history
set history=100

" colors
set background=dark
colorscheme ron
syntax on

" status bar
set laststatus=2
set ruler

" show line numbers
set number

" no bells please
set novisualbell
set noerrorbells

" highlight search results
set incsearch
set hlsearch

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

" autocomplete first on longest common than interate matches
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

" dont wrap text
set nowrap

" enable mouse control
set selectmode=mouse
set mouse=a
" mouse type
if has("mouse_sgr")
    set ttymouse=sgr
else
    set ttymouse=xterm2
end

" shortcuts for vim tabs
map <F5> <ESC>:tabp<RETURN>
map <F6> <ESC>:tabn<RETURN>
map <F7> <ESC>:bn<RETURN>
map <F8> <ESC>:bp<RETURN>
map <C-c> <ESC>:tabnew<RETURN>
map <C-d> <ESC>:q<RETURN>
map <C-e> <ESC>:tabedit %<RETURN>
nnoremap <C-x> <C-\><C-n>:e <C-r>=fnameescape(expand('%:p:h'))<CR>

"====[ Make the 81st column stand out ]====================
"highlight ColorColumn ctermbg=magenta
"call matchadd('ColorColumn', '\%81v', 100)

"=====[ Highlight matches when jumping to next ]=============
nnoremap <silent> n n:call HLNext(0.2)<cr>
nnoremap <silent> N N:call HLNext(0.2)<cr>

"=====[ Blink a red ring around the match ]=============
function! HLNext (blinktime)
	highlight RedOnRed ctermfg=red ctermbg=red
	let [bufnum, lnum, col, off] = getpos('.')
	let matchlen = strlen(matchstr(strpart(getline('.'),col-1),@/))
	echo matchlen
	let ring_pat = (lnum > 1 ? '\%'.(lnum-1).'l\%>'
		\ . max([col-4,1]) .'v\%<'.(col+matchlen+3).'v.\|' : '')
		\ . '\%'.lnum.'l\%>'.max([col-4,1]) .'v\%<'.col.'v.'
		\ . '\|'
		\ . '\%'.lnum.'l\%>'.max([col+matchlen-1,1])
		\ . 'v\%<'.(col+matchlen+3).'v.'
		\ . '\|'
		\ . '\%'.(lnum+1).'l\%>'.max([col-4,1])
		\ . 'v\%<'.(col+matchlen+3).'v.'
	let ring = matchadd('RedOnRed', ring_pat, 101)
	redraw
	exec 'sleep ' . float2nr(a:blinktime * 1000) . 'm'
	call matchdelete(ring)
	redraw
endfunction

" Dragvisuals plugin
vmap	<expr>	H	 DVB_Drag('left')
vmap	<expr>	L  DVB_Drag('right')
vmap	<expr>	J	 DVB_Drag('down')
vmap	<expr>	K	 DVB_Drag('up')
vmap	<expr>	D	 DVB_Duplicate()

" include folder config
set exrc
set secure
