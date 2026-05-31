local M = {}

function M.parse_hash(line)
  return line:match("^(%w+)")
end

function M.confirm_action(selected_line)
  local hash = M.parse_hash(selected_line)
  if hash then
    require("diffselect.actions").show_selected({ hash })
  end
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
          M.confirm_action(selected[1])
        end
      end,
    },
  })
end

return M
