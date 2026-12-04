set nocompatible
let &runtimepath = expand('<sfile>:p:h:h') . '/vim.symlink,' . &runtimepath
let &runtimepath = $ULTISNIPS_RTP . ',' . &runtimepath
if !empty($PARSER_RTP)
  let &runtimepath = $PARSER_RTP . ',' . &runtimepath
endif
let g:UltiSnipsSnippetDirectories = ['snips']
let g:UltiSnipsExpandTrigger = '<tab>'
runtime plugin/UltiSnips.vim

function! s:item(linter, line, code) abort
  return {'bufnr': bufnr(''), 'linter_name': a:linter, 'lnum': a:line, 'code': a:code}
endfunction

function! s:expand(filetype, lines, target, items) abort
  py3 UltiSnips_Manager._leaving_buffer()
  enew!
  call setline(1, a:lines)
  let &filetype = a:filetype
  let g:ale_buffer_info = {bufnr(''): {'loclist': a:items}}
  " Entries created in the previous buffer must refer to the current buffer.
  for l:item in g:ale_buffer_info[bufnr('')].loclist
    let l:item.bufnr = bufnr('')
  endfor
  call cursor(a:target, 1)
  call feedkeys("A\<Tab>", 'xt')
  call feedkeys("\<Esc>", 'xt')
  if getline(1) ==# 'UltiSnips Error:'
    call writefile(getline(1, '$'), '/dev/stderr')
  endif
  return getline(a:target)
endfunction

let g:ale_buffer_info = {bufnr(''): {'loclist': [
      \ s:item('eslint', 2, 'no-foo'),
      \ s:item('eslint', 2, 'no-foo'),
      \ s:item('eslint', 3, '@scope/rule'),
      \ s:item('shellcheck', 2, 'SC2086'),
      \ s:item('eslint', 1, 'earlier'),
      \ {'bufnr': bufnr(''), 'linter_name': 'eslint', 'lnum': 1, 'end_lnum': 3, 'code': 'spanning'},
      \ {'bufnr': bufnr('') + 1, 'linter_name': 'eslint', 'lnum': 2, 'code': 'other-buffer'},
      \ {'bufnr': bufnr(''), 'linter_name': 'eslint', 'lnum': 2},
      \ s:item('eslint', 2, ''),
      \ s:item('eslint', 2, v:null),
      \ ]}}
call assert_equal(['no-foo', '@scope/rule'], diagnostics#codes('eslint', 2, 3))
call assert_equal([], diagnostics#codes('eslint', 4, 4))
call assert_equal(['SC2086'], diagnostics#codes('shellcheck', 2, 2))
try
  call diagnostics#codes('eslint', 0, 1)
  call assert_report('Expected an invalid range to fail')
catch /^diagnostics#codes: expected a valid inclusive line range$/
endtry
unlet g:ale_buffer_info
call assert_equal([], diagnostics#codes('eslint', 1, 1))

call assert_equal('let x = foo; // eslint-disable-line no-foo, @scope/rule',
      \ s:expand('javascript', ['let x = foo; // eslint'], 1,
      \ [s:item('eslint', 1, 'no-foo'), s:item('eslint', 1, '@scope/rule')]))
call assert_equal('// eslint-disable-next-line no-foo',
      \ s:expand('typescript', ['// eslint', 'let x = foo;'], 1, [s:item('eslint', 2, 'no-foo')]))
call assert_equal('// eslint-disable-next-line no-foo',
      \ s:expand('typescriptreact', ['// eslint', 'let x = foo;'], 1, [s:item('eslint', 2, 'no-foo')]))
call assert_equal('// eslint',
      \ s:expand('javascript', ['// eslint', 'let x = foo;'], 1, [s:item('eslint', 1, 'no-foo')]))
call assert_equal('let x = foo; // eslint',
      \ s:expand('javascript', ['let x = foo; // eslint'], 1, [s:item('shellcheck', 1, 'SC2086')]))
call assert_equal('# shellcheck disable=',
      \ s:expand('sh', ['# shellcheck', 'echo ok'], 1, []))
call assert_equal('# shellcheck disable=SC2086,SC2154',
      \ s:expand('sh', ['# shellcheck', 'echo $x'], 1,
      \ [s:item('shellcheck', 2, 'SC2086'), s:item('shellcheck', 2, 'SC2154')]))
call assert_equal('# shellcheck disable=SC2086',
      \ s:expand('sh', ['# sc', 'echo $x'], 1, [s:item('shellcheck', 2, 'SC2086')]))
if has('nvim-0.12.0') && !empty($PARSER_RTP)
  call assert_equal('# shellcheck disable=SC2086,SC2154',
        \ s:expand('sh', ['# shellcheck', 'echo $x |', '  cat $y', 'echo $z'], 1,
        \ [s:item('shellcheck', 2, 'SC2086'), s:item('shellcheck', 3, 'SC2154'), s:item('shellcheck', 4, 'SC9999')]))
else
  call assert_equal('# shellcheck disable=SC2086',
        \ s:expand('sh', ['# shellcheck', 'echo $x |', '  cat $y'], 1,
        \ [s:item('shellcheck', 2, 'SC2086'), s:item('shellcheck', 3, 'SC2154')]))
endif

if !empty(v:errors)
  call writefile(v:errors, '/dev/stderr')
  cquit
endif
qa!
