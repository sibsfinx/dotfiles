" Restored from the 2020 Vundle-based .vimrc in this repo's history,
" ported to vim-plug and trimmed of plugins that are dead or need
" compiled helpers. Leader is "," (as in 2020); \ is still Vim's default
" if you remove the mapleader line.

set nocompatible

let mapleader = ","

" ---------------------------------------------------------------- plugins
" vim-plug lives in ~/.vim/autoload/plug.vim (install/vim.sh copies it)
call plug#begin('~/.vim/plugged')

" editing
Plug 'tpope/vim-sensible'
Plug 'tpope/vim-sleuth'
Plug 'tpope/vim-surround'
Plug 'tpope/vim-commentary'
Plug 'tpope/vim-repeat'
Plug 'tpope/vim-unimpaired'
Plug 'tpope/vim-endwise'
Plug 'godlygeek/tabular'
Plug 'mattn/emmet-vim'
Plug 'ervandew/supertab'
Plug 'editorconfig/editorconfig-vim'

" navigation / tools
Plug 'preservim/nerdtree'
Plug 'ctrlpvim/ctrlp.vim'
Plug 'mileszs/ack.vim'
Plug 'jeetsukumaran/vim-buffergator'
Plug 'preservim/tagbar'
Plug 'mbbill/undotree'
Plug 'tpope/vim-fugitive'
Plug 'tpope/vim-projectionist'
Plug 'tpope/vim-dispatch'

" looks
Plug 'vim-airline/vim-airline'
Plug 'nanotech/jellybeans.vim'

" languages: polyglot covers ts/tsx/js/jsx/json/markdown/mdx/yaml/toml/ruby/go/rust/
" sh/docker/terraform/... that were separate plugins before
Plug 'sheerun/vim-polyglot'
Plug 'tpope/vim-rails'
Plug 'tpope/vim-bundler'

call plug#end()

syntax on
filetype plugin indent on

" ---------------------------------------------------------------- settings
set history=500
set backspace=eol,start,indent
set wildmenu
set visualbell
set mouse=a
set lazyredraw
set cursorline
set hidden
set nofoldenable
set nowrap
set number
set laststatus=2
set showmatch
set hlsearch
set ignorecase
set smartcase

set nobackup
set nowritebackup
set noswapfile

set autoindent
set tabstop=4
set shiftwidth=4
set expandtab

set t_Co=256
silent! colorscheme jellybeans

" system clipboard (macOS uses "unnamed", Linux "unnamedplus")
if has('clipboard')
  set clipboard^=unnamed,unnamedplus
endif

" persistent undo
if has('persistent_undo')
  let s:undodir = expand('~/.vim/undo')
  if !isdirectory(s:undodir) | call mkdir(s:undodir, 'p', 0700) | endif
  let &undodir = s:undodir
  set undofile
endif

" never persist undo history or marks for temp files: `sops file.yaml`,
" `git commit` and friends open decrypted/secret content in $TMPDIR
augroup sibsfinx_tmpfiles
  autocmd!
  autocmd BufReadPre,BufNewFile /tmp/*,/private/tmp/*,/var/folders/*,/private/var/folders/*,*.dec.*,*.decrypted.*
        \ setlocal noundofile | setlocal nobackup | setlocal nowritebackup
augroup END
set viminfo+=r/tmp,r/private/tmp,r/var/folders,r/private/var/folders

augroup sibsfinx_filetypes
  autocmd!
  " treat foo-bar as one word in web files
  autocmd FileType css,scss,less,html,javascriptreact,typescriptreact,vue,svelte,astro,markdown.mdx setlocal iskeyword+=-
  " 2-space indent for the web/config formats you use
  autocmd FileType javascript,javascriptreact,typescript,typescriptreact,json,jsonc,yaml,markdown,markdown.mdx,html,css,scss,vue,svelte,astro setlocal shiftwidth=2 tabstop=2
  autocmd BufRead,BufNewFile *.mdx set filetype=markdown.mdx
  " Markdown: wrap prose, spell-check
  autocmd FileType markdown,markdown.mdx setlocal wrap linebreak spell spelllang=en_us
  autocmd BufRead,BufNewFile {Vagrantfile,Gemfile,Capfile} set filetype=ruby
  " strip trailing whitespace on save
  autocmd BufWritePre * :%s/\s\+$//e
augroup END

let g:vim_json_syntax_conceal = 0
let g:vim_markdown_folding_disabled = 1
let g:vim_markdown_frontmatter = 1
let g:user_emmet_install_global = 0
let g:user_emmet_settings = {'javascript': {'extends': 'jsx'}, 'typescript': {'extends': 'tsx'}}
autocmd FileType html,css,scss,javascriptreact,typescriptreact,vue,svelte,astro EmmetInstall
" Tab completion (supertab): the language's own completion first (omnifunc, or the
" syntax keywords when the filetype has none, so `fun<Tab>` gives `function` even in an
" empty file), then words from open buffers
let g:omni_syntax_ignorecase = 0
let g:SuperTabDefaultCompletionType = 'context'
let g:SuperTabContextDefaultCompletionType = '<c-x><c-u>'
augroup sibsfinx_completion
  autocmd!
  autocmd FileType * if &omnifunc ==# '' | setlocal omnifunc=syntaxcomplete#Complete | endif
  autocmd FileType * call SuperTabChain(&omnifunc, '<c-p>')
augroup END
let g:buffergator_viewport_split_policy = "B"
let g:buffergator_sort_regime = "mru"
let NERDTreeIgnore = ['\.pyc$']
" polyglot's TypeScript ftplugin forces a Tagbar definition that breaks Universal
" Ctags ("Language typescript already defined"); use Tagbar's built-in one instead
autocmd FileType typescript,typescriptreact silent! unlet g:tagbar_type_typescript

" :Ack uses ripgrep or the silver searcher when installed
if executable('rg')
  let g:ackprg = 'rg --vimgrep --smart-case'
elseif executable('ag')
  let g:ackprg = 'ag --vimgrep'
endif

" ---------------------------------------------------------------- mappings
nmap <F8> :TagbarToggle<CR>
nnoremap <F5> :UndotreeToggle<CR>

" Ctrl-h/j/k/l to move between splits
map <C-k> <C-w><Up>
map <C-j> <C-w><Down>
map <C-l> <C-w><Right>
map <C-h> <C-w><Left>

" F4 toggles paste mode
nmap <silent> <F4> :set invpaste<CR>:set paste?<CR>
imap <silent> <F4> <ESC>:set invpaste<CR>:set paste?<CR>

" F1 paste from / F2 copy to the macOS clipboard
nmap <F1> :set paste<CR>:r !pbpaste<CR>:set nopaste<CR>
imap <F1> <Esc>:set paste<CR>:r !pbpaste<CR>:set nopaste<CR>
nmap <F2> :.w !pbcopy<CR><CR>
vmap <F2> :w !pbcopy<CR><CR>

" ,fef  re-indent the whole file
nnoremap <leader>fef :normal! gg=G``<CR>
" ,tw   toggle wrap
nmap <silent> <leader>tw :set invwrap<CR>:set wrap?<CR>
" ,fc   jump to next merge-conflict marker
nmap <silent> <leader>fc <ESC>/\v^[<=>]{7}( .*\|$)<CR>
" ,u / ,l  upper / lower-case the word under cursor
nmap <leader>u mQviwU`Q
nmap <leader>l mQviwu`Q
" ,e  expand an emmet abbreviation (div.card>ul>li*3) in html/jsx/tsx/vue/svelte
"     (in insert mode use emmet's default Ctrl-y ,)
nmap <leader>e <plug>(emmet-expand-abbr)

" NERDTree: ,, toggle, Ctrl-\ reveal current file
nmap <silent> <leader><leader> :NERDTreeToggle<CR>
nmap <C-\> :NERDTreeFind<CR>

" // clear search highlight, ,hl toggle it
nmap <silent> // :nohlsearch<CR>
nnoremap <leader>hl :set hlsearch! hlsearch?<CR>

" :w!! save with sudo
cmap w!! w !sudo tee > /dev/null %

" ,y / ,p  copy/paste between Vim instances via ~/.vbuf
vmap <leader>y :w! ~/.vbuf<CR>
nmap <leader>y :.w! ~/.vbuf<CR>
nmap <leader>p :r ~/.vbuf<CR>

" :Cheat or ,ch  open the cheatsheet (VIM.md next to this .vimrc) rendered by glow
"                in a split (scroll with j/k, q closes it). :Cheat! opens the raw Markdown.
let s:dotfiles = fnamemodify(resolve(expand('<sfile>:p')), ':h')
function! s:Cheat(raw) abort
  let l:file = s:dotfiles . '/VIM.md'
  if !filereadable(l:file)
    echohl ErrorMsg | echo 'Cheatsheet not found: ' . l:file | echohl None
    return
  endif
  if !a:raw && executable('glow') && has('terminal')
    botright vnew
    call term_start(['glow', '--pager', '--width', string(max([60, winwidth(0) - 4])), l:file],
          \ {'curwin': 1, 'term_finish': 'close', 'term_kill': 'term', 'term_name': 'cheatsheet'})
    return
  endif
  execute 'botright vsplit' fnameescape(l:file)
  " without glow: hide the Markdown markup (**, `, links) instead
  setlocal readonly nomodifiable nospell conceallevel=2 concealcursor=nc
endfunction
command! -bang Cheat call s:Cheat(<bang>0)
nnoremap <silent> <leader>ch :Cheat<CR>

" AI coding agents, each in a terminal split on the right (same keys as nvim):
"   ,ac Claude Code   ,ax Codex   ,ao OpenCode   ,au Cursor agent
"   ,as (visual) copy the selection with its file and line numbers, then open Claude;
"       paste it into the prompt with Cmd-v
function! s:Agent(cmd) abort
  if !executable(a:cmd)
    echohl ErrorMsg | echo a:cmd . ' not found on PATH' | echohl None
    return
  endif
  let l:buf = filter(term_list(), 'bufname(v:val) ==# a:cmd')
  if len(l:buf)
    let l:win = bufwinnr(l:buf[0])
    if l:win > 0 | execute l:win . 'wincmd w' | else | execute 'botright vertical sbuffer' l:buf[0] | endif
    return
  endif
  botright vnew
  call term_start([a:cmd], {'curwin': 1, 'term_finish': 'close', 'term_name': a:cmd})
endfunction
function! s:Claude() abort
  call s:Agent('claude')
endfunction
command! Claude call s:Agent('claude')
command! Codex call s:Agent('codex')
command! OpenCode call s:Agent('opencode')
command! Cursor call s:Agent('cursor-agent')
nnoremap <silent> <leader>ac :Claude<CR>
nnoremap <silent> <leader>ax :Codex<CR>
nnoremap <silent> <leader>ao :OpenCode<CR>
nnoremap <silent> <leader>au :Cursor<CR>
function! s:ClaudeSend() range abort
  let l:text = expand('%') . ':' . a:firstline . '-' . a:lastline . "\n" . join(getline(a:firstline, a:lastline), "\n")
  if has('clipboard') | let @+ = l:text | else | call system('pbcopy', l:text) | endif
  call s:Claude()
endfunction
xnoremap <silent> <leader>as :call <SID>ClaudeSend()<CR>

if filereadable(expand("~/.vimrc.after"))
  source ~/.vimrc.after
endif
