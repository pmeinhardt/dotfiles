local M = {}

local command_types = {
  command = true,
  declaration_command = true,
  unset_command = true,
  variable_assignment = true,
  variable_assignments = true,
  redirected_statement = true,
  negated_command = true,
  pipeline = true,
  list = true,
  compound_statement = true,
  subshell = true,
  function_definition = true,
  if_statement = true,
  for_statement = true,
  while_statement = true,
  case_statement = true,
  test_command = true,
}

function M.shell_command_end(first_line)
  local buffer = vim.api.nvim_get_current_buf()
  local line = vim.api.nvim_buf_get_lines(buffer, first_line - 1, first_line, false)[1]
  local column = line and line:find('%S')
  if not column or line:sub(column, column) == '#' then
    return first_line
  end

  if #vim.api.nvim_get_runtime_file('parser/bash.*', false) == 0 then
    return first_line
  end
  local loaded, err = vim.treesitter.language.add('bash')
  if not loaded then
    error(err)
  end
  local parser = vim.treesitter.get_parser(buffer, 'bash')
  local tree = parser:parse()[1]
  local node = tree:root():named_descendant_for_range(first_line - 1, column - 1, first_line - 1, column - 1)
  local command
  while node do
    local start_row = node:start()
    if start_row ~= first_line - 1 then
      break
    end
    if command_types[node:type()] then
      command = node
    end
    node = node:parent()
  end

  if not command or command:has_error() then
    return first_line
  end
  local _, _, end_row, end_column = command:range()
  return math.max(first_line, end_row + (end_column > 0 and 1 or 0))
end

return M
