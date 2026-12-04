set nocompatible
let &runtimepath = expand('<sfile>:p:h:h') . '/vim.symlink,' . $PARSER_RTP . ',' . &runtimepath

function! s:end(lines, first) abort
  enew!
  call setline(1, a:lines)
  return luaeval("require('diagnostics').shell_command_end(_A)", a:first)
endfunction

call assert_equal(2, s:end(['# shellcheck', 'echo ok', 'echo next'], 2))
call assert_equal(3, s:end(['# shellcheck', 'echo one |', '  cat', 'echo next'], 2))
call assert_equal(3, s:end(['# shellcheck', 'echo one &&', '  echo two', 'echo next'], 2))
call assert_equal(4, s:end(['# shellcheck', 'if true; then', '  echo ok', 'fi', 'echo next'], 2))
call assert_equal(3, s:end(['if true; then', '  # shellcheck', '  echo ok', 'fi'], 3))
call assert_equal(2, s:end(['# shellcheck', '# comment', 'echo ok'], 2))
call assert_equal(2, s:end(['# shellcheck', '', 'echo ok'], 2))
call assert_equal(2, s:end(['# shellcheck', 'if true; then'], 2))

if !empty(v:errors)
  call writefile(v:errors, '/dev/stderr')
  cquit
endif
qa!
