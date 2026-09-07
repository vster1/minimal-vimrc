" Minimal vimrc: numbers, indentation, and a few quiet defaults.
" install.sh links this file to ~/.vimrc.

set nocompatible

" Line numbers
set number
set relativenumber
set numberwidth=4

" Indentation
set autoindent
set smartindent
set expandtab
set shiftwidth=4
set softtabstop=4
set tabstop=4
set shiftround

" Search
set incsearch
set hlsearch
set ignorecase
set smartcase

" Interface
set showcmd
set showmatch
set ruler
set laststatus=2
set wildmenu
set wildmode=longest:full,full

" Files and history
set hidden
set noswapfile
set backupdir=~/.vim/backup//
set undodir=~/.vim/undo//
set history=200

" Wrapping
set wrap
set linebreak
set breakindent
set scrolloff=3
set sidescrolloff=5

" Whitespace visibility
set list
set listchars=tab:>-,trail:-,extends:>,precedes:<

" Key mappings
let mapleader = ","
nnoremap <leader>w :write<CR>
nnoremap <leader>q :quit<CR>
nnoremap <leader>h :nohlsearch<CR>
nnoremap <leader>n :set number! relativenumber!<CR>

" Per-filetype indentation
if has("autocmd")
  augroup minimal_indent
    autocmd!
    autocmd FileType yaml setlocal shiftwidth=2 softtabstop=2 tabstop=2
    autocmd FileType sh,bash setlocal shiftwidth=2 softtabstop=2 tabstop=2
    autocmd FileType make setlocal noexpandtab
  augroup END
endif

" Restore the cursor where it was last time
if has("autocmd")
  augroup cursor_restore
    autocmd!
    autocmd BufReadPost *
      \ if line("'\"") > 1 && line("'\"") <= line("$") |
      \   execute "normal! g`\"" |
      \ endif
  augroup END
endif
