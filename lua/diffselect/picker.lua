local M = {}

function M.parse_hash(line)
  if not line then
    return nil
  end
  return line:match("^(%w+)")
end

function M.get_older_commits(commits, start_line)
  local start_idx = nil
  for i, c in ipairs(commits) do
    if c == start_line then
      start_idx = i
      break
    end
  end
  if not start_idx then
    return {}
  end

  local filtered = {}
  for i = start_idx, #commits do
    table.insert(filtered, commits[i])
  end
  return filtered
end

function M.confirm_action(selected_line)
  local hash = M.parse_hash(selected_line)
  if hash then
    require("diffselect.actions").show_selected({ hash })
  end
end

function M.range_confirm_action(start_line, end_line)
  local start_hash = M.parse_hash(start_line)
  local end_hash = M.parse_hash(end_line)
  if start_hash and end_hash then
    require("diffselect.actions").show_selected({ start_hash, end_hash })
  end
end

function M.open_picker2(commits, start_line)
  local filtered = M.get_older_commits(commits, start_line)
  if #filtered == 0 then
    return
  end

  local start_hash = M.parse_hash(start_line)

  require("fzf-lua").fzf_exec(filtered, {
    prompt = "Range end> ",
    previewer = function(item)
      local hash = M.parse_hash(item)
      if not hash then
        return ""
      end
      return vim.fn.systemlist("git diff --stat " .. start_hash .. ".." .. hash)
    end,
    actions = {
      ["default"] = function(selected)
        if selected and #selected > 0 then
          M.range_confirm_action(start_line, selected[1])
        end
      end,
    },
  })
end

function M.open(commits)
  if #commits == 0 then
    return
  end

  require("fzf-lua").fzf_exec(commits, {
    prompt = "Commits> ",
    previewer = function(item)
      local hash = M.parse_hash(item)
      if not hash then
        return ""
      end
      return vim.fn.systemlist("git show --stat " .. hash)
    end,
    actions = {
      ["default"] = function(selected)
        if selected and #selected > 0 then
          M.open_picker2(commits, selected[1])
        end
      end,
    },
  })
end

return M
