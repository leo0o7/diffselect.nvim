local M = {}

M.config = {
  max_count = 300,
  cmd = "DiffSelect",
  keys = "<leader>ds",
  diff = function(hashes)
    if #hashes == 0 then
      vim.notify("No commits selected", vim.log.levels.INFO)
      return
    end

    if #hashes == 1 then
      vim.cmd("DiffviewOpen " .. hashes[1] .. "^.." .. hashes[1])
    else
      vim.cmd("DiffviewOpen " .. hashes[1] .. "^.." .. hashes[#hashes])
    end
  end,
  preview_single = "git show --color=always --stat {1}",
  preview_range = "git diff --color=always --stat {1}^..{1}",
  prompt_start = "Start commit> ",
  prompt_end = "End commit> ",
}

function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})
end

function M.open()
  require("diffselect.log").get_commits(function(commits)
    if #commits == 0 then
      vim.notify("No git commits found", vim.log.levels.WARN)
      return
    end
    require("diffselect.picker").open(commits)
  end)
end

return M
