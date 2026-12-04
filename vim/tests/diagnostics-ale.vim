set nocompatible
let &runtimepath = expand('<sfile>:p:h:h') . '/vim.symlink,' . $ALE_RTP . ',' . $ULTISNIPS_RTP . ',' . &runtimepath
let g:UltiSnipsSnippetDirectories = ['snips']
let g:UltiSnipsExpandTrigger = '<tab>'
let g:ale_linters = {'sh': ['shellcheck']}
let g:ale_lint_on_enter = 0
let g:ale_lint_on_text_changed = 'never'
runtime plugin/ale.vim
runtime plugin/UltiSnips.vim

call setline(1, ['#!/bin/sh', '# sc', 'echo $value'])
set filetype=sh
ALELint
for s:attempt in range(50)
  if !empty(diagnostics#codes('shellcheck', 3, 3))
    break
  endif
  sleep 100m
endfor
let s:codes = diagnostics#codes('shellcheck', 3, 3)
call assert_true(index(s:codes, 'SC2086') >= 0, string(s:codes))
call assert_true(index(s:codes, 'SC2154') >= 0, string(s:codes))
call cursor(2, 1)
call feedkeys("A\<Tab>", 'xt')
call feedkeys("\<Esc>", 'xt')
call assert_equal('# shellcheck disable=' . join(s:codes, ','), getline(2))

if !empty(v:errors)
  call writefile(v:errors, '/dev/stderr')
  cquit
endif
qa!
