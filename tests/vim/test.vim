" Tests for the classic .vimrc. Run with `make test-vim` (tests/run.sh vim).
" Each check writes "ok" or "FAIL" to $TEST_RESULTS; run.sh prints them and fails on FAIL.

let s:results = []
let s:fixtures = expand('<sfile>:p:h:h') . '/fixtures'

function! s:Check(name, ok, ...) abort
  call add(s:results, (a:ok ? 'ok    ' : 'FAIL  ') . a:name . (a:ok || !a:0 ? '' : '   (' . a:1 . ')'))
endfunction

function! s:Run(name, fn) abort
  try
    call call(a:fn, [])
  catch
    call s:Check(a:name, 0, v:exception . ' @ ' . v:throwpoint)
  endtry
  silent! only!
  silent! %bwipeout!
endfunction

function! s:WinFiletypes() abort
  return map(range(1, winnr('$')), 'getbufvar(winbufnr(v:val), "&filetype")')
endfunction

" ------------------------------------------------------------------ startup
function! s:TestStartup() abort
  let l:errors = filter(split(execute('messages'), "\n"), 'v:val =~# "\\v^E\\d+|Error detected"')
  call s:Check('starts without errors', empty(l:errors), join(l:errors, ' | '))
  call s:Check('leader is ","', get(g:, 'mapleader', '') ==# ',')
  call s:Check('jellybeans colours', get(g:, 'colors_name', '') ==# 'jellybeans')
  let l:missing = filter(keys(g:plugs), '!isdirectory(g:plugs[v:val].dir)')
  call s:Check(len(g:plugs) . ' plugins installed', empty(l:missing), 'missing: ' . join(l:missing, ', '))
endfunction

" ------------------------------------------------------------------ keys
function! s:TestMappings() abort
  let l:expect = {
        \ ',,': 'NERDTreeToggle', '<C-\>': 'NERDTreeFind', '<C-P>': 'ctrlp',
        \ '<C-H>': '<C-W><Left>', '<C-J>': '<C-W><Down>', '<C-K>': '<C-W><Up>', '<C-L>': '<C-W><Right>',
        \ '<F4>': 'invpaste', '<F5>': 'UndotreeToggle', '<F8>': 'TagbarToggle',
        \ '<F1>': 'pbpaste', '<F2>': 'pbcopy', '//': 'nohlsearch', ',hl': 'hlsearch',
        \ ',fef': 'gg=G', ',tw': 'invwrap', ',fc': '[<=>]{7}', ',u': 'viwU', ',l': 'viwu',
        \ ',e': 'emmet-expand-abbr', ',y': '.vbuf', ',p': '.vbuf', ',ch': 'Cheat', ',ac': 'Claude', ',ax': 'Codex', ',ao': 'OpenCode', ',au': 'Cursor',
        \ }
  for [l:lhs, l:want] in items(l:expect)
    let l:rhs = maparg(l:lhs, 'n')
    call s:Check('normal map ' . l:lhs, stridx(l:rhs, l:want) >= 0, 'got "' . l:rhs . '"')
  endfor
  call s:Check('visual map ,as copies the selection for Claude', stridx(maparg(',as', 'x'), 'Claude') >= 0)
  call s:Check('[b / ]b switch buffers (unimpaired)', maparg('[b', 'n') !=# '' && maparg(']b', 'n') !=# '')
  call s:Check('command map w!!', stridx(maparg('w!!', 'c'), 'sudo tee') >= 0)
  for l:cmd in ['NERDTreeToggle', 'CtrlP', 'Ack', 'TagbarToggle', 'UndotreeToggle', 'Git',
        \ 'Gdiffsplit', 'Tabularize', 'BuffergatorOpen', 'Cheat', 'Claude', 'Codex', 'OpenCode', 'Cursor', 'Dispatch']
    call s:Check(':' . l:cmd . ' exists', exists(':' . l:cmd) == 2)
  endfor
endfunction

" ------------------------------------------------------------------ windows
function! s:TestSplitNavigation() abort
  execute 'edit' s:fixtures . '/sample.ts'
  vsplit | split
  let l:start = winnr()
  execute "normal \<C-l>"
  let l:right = winnr()
  execute "normal \<C-h>"
  let l:back = winnr()
  execute "normal \<C-j>"
  let l:down = winnr()
  execute "normal \<C-k>"
  call s:Check('Ctrl-l / Ctrl-h move between splits', l:right != l:start && l:back == l:start)
  call s:Check('Ctrl-j / Ctrl-k move between splits', l:down != l:start && winnr() == l:start)
endfunction

function! s:TestNerdtree() abort
  execute 'edit' s:fixtures . '/sample.ts'
  normal ,,
  call s:Check(',, opens NERDTree', index(s:WinFiletypes(), 'nerdtree') >= 0, string(s:WinFiletypes()))
  normal ,,
  call s:Check(',, closes NERDTree', index(s:WinFiletypes(), 'nerdtree') < 0)
endfunction

" ------------------------------------------------------------------ cheatsheet
function! s:TestCheat() abort
  normal ,ch
  if executable('glow') && has('terminal')
    let l:term = filter(term_list(), 'bufname(v:val) ==# "cheatsheet"')
    call s:Check(',ch opens the rendered cheatsheet (glow)', len(l:term) == 1)
    if len(l:term)
      call term_wait(l:term[0], 2000)
      sleep 1500m
      let l:text = join(map(range(1, 10), 'term_getline(l:term[0], v:val)'))
      call s:Check('rendered cheatsheet shows its title', l:text =~# 'Vim cheatsheet', l:text)
      call s:Check('rendered cheatsheet hides Markdown markup', l:text !~# '\*\*', l:text)
      call job_stop(term_getjob(l:term[0]))
    endif
  endif
  silent! only!
  Cheat!
  call s:Check(':Cheat! opens VIM.md', expand('%:t') ==# 'VIM.md')
  call s:Check(':Cheat! is read-only', &readonly && !&modifiable)
  call s:Check(':Cheat! hides markup (conceallevel 2)', &conceallevel == 2)
endfunction

" ------------------------------------------------------------------ AI
function! s:TestClaude() abort
  for [l:keys, l:cmd] in [[',ac', 'claude'], [',ax', 'codex'], [',ao', 'opencode'], [',au', 'cursor-agent']]
    if !executable(l:cmd)
      call s:Check(l:cmd . ' on PATH (skipping ' . l:keys . ')', 0)
      continue
    endif
    execute 'normal' l:keys
    let l:term = filter(term_list(), 'bufname(v:val) ==# l:cmd')
    call s:Check(l:keys . ' opens ' . l:cmd . ' in a terminal split', len(l:term) == 1 && winnr('$') == 2)
    if len(l:term) && l:cmd ==# 'claude'
      " Ctrl-w h from inside the terminal split goes back to the file on the left
      call feedkeys("\<C-w>h", 'xt')
      call s:Check('Ctrl-w h leaves a terminal split', &buftype !=# 'terminal', &buftype)
    endif
    if len(l:term) | call job_stop(term_getjob(l:term[0]), 'kill') | endif
    silent! only!
  endfor
endfunction

" ------------------------------------------------------------------ Tagbar (F8)
function! s:TagbarText(file) abort
  execute 'edit' s:fixtures . '/' . a:file
  TagbarOpen
  sleep 300m
  let l:lines = []
  for l:w in range(1, winnr('$'))
    if getbufvar(winbufnr(l:w), '&filetype') ==# 'tagbar'
      let l:lines = getbufline(winbufnr(l:w), 1, '$')
    endif
  endfor
  TagbarClose
  return join(l:lines, "\n")
endfunction

function! s:TestTagbar() abort
  call s:Check('Universal Ctags is installed', system('ctags --version') =~# 'Universal Ctags')
  for [l:file, l:tags] in [['sample.ts', ['hello', 'Foo', 'bar']], ['sample.rb', ['User', 'name']],
        \ ['sample.py', ['greet', 'Thing']], ['sample.sh', ['deploy']]]
    let l:text = s:TagbarText(l:file)
    let l:missing = filter(copy(l:tags), 'l:text !~# "\\<" . v:val . "\\>"')
    call s:Check('F8 Tagbar outlines ' . l:file, empty(l:missing), 'missing ' . join(l:missing, ', ') . ' in: ' . substitute(l:text, "\n", ' ', 'g'))
  endfor
endfunction

" ------------------------------------------------------------------ completion (Tab)
function! s:Complete(ft, typed) abort
  enew!
  execute 'setfiletype' a:ft
  call feedkeys('i' . a:typed . "\<Tab>\<Esc>", 'xt')
  let l:line = getline(1)
  bwipeout!
  return l:line
endfunction

function! s:TestCompletion() abort
  " Tab in insert mode completes language keywords even in an empty file
  " (your screenshot: `export fun` + Tab used to say "Pattern not found")
  for [l:ft, l:typed, l:want] in [['typescript', 'export fun', 'export func'],
        \ ['typescript', 'interf', 'interface'], ['ruby', 'modu', 'module'], ['python', 'retu', 'return']]
    let l:got = s:Complete(l:ft, l:typed)
    call s:Check('Tab completes "' . l:typed . '" in ' . l:ft, stridx(l:got, l:want) == 0, 'got "' . l:got . '"')
  endfor
  enew!
  setfiletype typescript
  let l:words = filter(syntaxcomplete#OmniSyntaxList(), 'v:val =~# "^fun"')
  call s:Check('"function" is offered for "fun" in typescript', index(l:words, 'function') >= 0,
        \ len(l:words) . ' candidates: ' . join(l:words[:5], ' '))
  " when the language has nothing, Tab falls back to words from open buffers (Ctrl-p)
  call s:Check('Tab falls back to buffer words', get(b:, 'SuperTabChain', []) == [&omnifunc, '<c-p>'],
        \ string(get(b:, 'SuperTabChain', [])))
  bwipeout!
endfunction

" ------------------------------------------------------------------ saving
function! s:TestSaving() abort
  let l:dir = fnamemodify(tempname(), ':h') . '/vimtest-' . getpid()
  call mkdir(l:dir, 'p')
  execute 'edit' l:dir . '/a.txt'
  call setline(1, ['trailing   ', 'ok'])
  write
  call s:Check('trailing whitespace stripped on save', readfile(l:dir . '/a.txt')[0] ==# 'trailing')
  call s:Check('no undo file for temp files (sops, git commit)', !&undofile)
  bwipeout!
  call delete(l:dir, 'rf')
  call s:Check('persistent undo on for normal files', &g:undofile)
endfunction

for s:t in ['Startup', 'Mappings', 'SplitNavigation', 'Nerdtree', 'Cheat', 'Claude', 'Tagbar', 'Completion', 'Saving']
  call s:Run(s:t, function('s:Test' . s:t))
endfor

call writefile(s:results, $TEST_RESULTS)
qa!
