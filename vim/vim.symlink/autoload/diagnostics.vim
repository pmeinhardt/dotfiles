" Return distinct ALE codes whose diagnostics start in the inclusive line range.
function! diagnostics#codes(linter, first_line, last_line) abort
  if type(a:first_line) != v:t_number || type(a:last_line) != v:t_number
        \ || a:first_line < 1 || a:last_line < a:first_line
    throw 'diagnostics#codes: expected a valid inclusive line range'
  endif

  let l:buffer = bufnr('')
  let l:info = get(get(g:, 'ale_buffer_info', {}), l:buffer, {})
  let l:codes = []

  for l:item in get(l:info, 'loclist', [])
    let l:line = get(l:item, 'lnum', 0)
    let l:code = get(l:item, 'code', '')
    if get(l:item, 'bufnr', l:buffer) == l:buffer
          \ && get(l:item, 'linter_name', '') ==# a:linter
          \ && l:line >= a:first_line && l:line <= a:last_line
          \ && type(l:code) == v:t_string && !empty(l:code)
          \ && index(l:codes, l:code) < 0
      call add(l:codes, l:code)
    endif
  endfor

  return l:codes
endfunction

" Prefer the next shell command's range when a Tree-sitter parser is available.
function! diagnostics#shellcheck_codes() abort
  let l:first_line = line('.') + 1
  let l:last_line = l:first_line
  if has('nvim-0.12.0')
    let l:last_line = luaeval("require('diagnostics').shell_command_end(_A)", l:first_line)
  endif
  return diagnostics#codes('shellcheck', l:first_line, l:last_line)
endfunction
