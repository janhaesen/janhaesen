" Settings supported by both Vim and IdeaVim.
let mapleader = " "

set autoindent
set mouse=a
set number
set relativenumber
set scrolloff=5
set sidescrolloff=5
set ignorecase
set smartcase
set incsearch
set hlsearch
set showcmd
set nostartofline
set timeout
set timeoutlen=700

" Keep the system clipboard separate; use Space-y / Space-p explicitly.
nnoremap <leader>y "+y
xnoremap <leader>y "+y
nnoremap <leader>Y "+y$
nnoremap <leader>p "+p
nnoremap <leader>P "+P

" Preserve the old Y behavior, with a nonrecursive Normal-mode mapping.
nnoremap Y y$
nnoremap <leader><Space> :nohlsearch<CR>
nnoremap <leader>w :write<CR>
nnoremap <C-L> :nohlsearch<CR><C-L>

" Keep a Visual selection when changing indentation.
xnoremap < <gv
xnoremap > >gv
