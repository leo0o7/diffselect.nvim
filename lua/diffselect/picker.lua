local M = {}

local function strip_ansi(s)
  return s:gsub("\x1b%[[%d;]*m", "")
end

function M.parse_hash(line)
  if not line then
    return nil
  end
  return strip_ansi(line):match("^(%w+)")
end

function M.get_older_commits(commits, start_line)
  local start_hash = M.parse_hash(start_line)
  if not start_hash then
    return {}
  end

  for i, c in ipairs(commits) do
    if M.parse_hash(c) == start_hash then
      local filtered = {}
      for j = i, #commits do
        table.insert(filtered, commits[j])
      end
      return filtered
    end
  end
  return {}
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
    vim.notify("No older commits found (selected commit may be the oldest)", vim.log.levels.WARN)
    return
  end

  local start_hash = M.parse_hash(start_line)

  require("fzf-lua").fzf_exec(filtered, {
    prompt = "End commit> ",
    preview = "git diff --color=always --stat " .. start_hash .. "^..{1}",
    ansi = true,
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
    prompt = "Start commit> ",
    preview = "git show --color=always --stat {1}",
    ansi = true,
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
