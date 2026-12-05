function! diagnostic#codes(linter, buffer, line) abort
  if get(g:, 'ale_enabled', 0) == 0 || get(b:, 'ale_enabled', 1) == 0
    return []
  endif

  if type(a:line) != v:t_number || a:line <= 0
    throw 'diagnostics#codes: expected a valid line number'
  endif

  let l:info = get(get(g:, 'ale_buffer_info', {}), a:buffer, {})

  let l:codes = []

  for l:item in get(l:info, 'loclist', [])
    let l:code = get(l:item, 'code', '')

    if type(l:code) != v:t_string  || empty(l:code)
      continue
    endif

    if get(l:item, 'bufnr', a:buffer) == a:buffer
          \ && get(l:item, 'lnum', 0) == a:line
          \ && get(l:item, 'linter_name', '') ==# a:linter
          \ && index(l:codes, l:code) < 0
      call add(l:codes, l:code)
    endif
  endfor

  return sort(l:codes)
endfunction
