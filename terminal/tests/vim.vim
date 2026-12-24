" Check shared behavior after a reload and keep terminal-specific state working.
source ~/.vimrc
call assert_equal(' ', g:mapleader)
call assert_equal(700, &timeoutlen)
call assert_true(&autoindent)
call assert_equal('a', &mouse)
call assert_equal(100, &ttimeoutlen)
call assert_equal(':write<CR>', maparg(' w', 'n'))

" IdeaVim must inherit Vim's mappings before adding IDE actions. Check that
" each action stays behind the leader and does not replace a shared mapping.
let s:idea = filter(readfile(expand('~/.ideavimrc')), {_, line -> line =~# '^\s*\a'})
call assert_equal('source ~/.vimrc', s:idea[0])
call assert_equal('source ~/.ideavimrc.local', s:idea[-1])
call assert_equal(['sethandler a:vim'], filter(copy(s:idea), 'v:val =~# "^sethandler "'))
for s:line in s:idea
  if s:line =~# '<Action>'
    let s:key = split(s:line)[1]
    call assert_match('^<leader>', s:key)
    call assert_equal('', maparg(substitute(s:key, '^<leader>', g:mapleader, ''), 'n'), s:key)
  endif
endfor

" Verify the customized Y behavior in an actual buffer.
call setline(1, ['alpha beta', 'second line'])
call cursor(1, 7)
execute "normal Y"
call assert_equal('beta', getreg('"'))
call assert_equal('v', getregtype('"'))

" Visual indentation should keep the selected lines available for another >.
execute "normal ggVj>>"
call assert_equal('        alpha beta', getline(1))
call assert_equal('        second line', getline(2))
execute "normal! \<Esc>"

" Persist an edit so the installation test can undo it in a second process.
enew!
execute 'edit ' . fnameescape(expand('~/undo-check.txt'))
call setline(1, 'before')
write
" Separate undo blocks, as if returning to Normal mode between edits.
execute "normal! A after\<Esc>"
write

if !empty(v:errors)
  for s:error in v:errors
    echom s:error
  endfor
  cquit
endif
qa!
