" Verify config reload and the customized Y behavior in an actual buffer.
source ~/.vimrc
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
