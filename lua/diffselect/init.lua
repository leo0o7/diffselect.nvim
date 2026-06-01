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
  local old_cmd = M.config.cmd
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})

  if M.config.cmd ~= old_cmd then
    if old_cmd then
      pcall(vim.api.nvim_del_user_command, old_cmd)
    end
    if M.config.cmd then
      vim.api.nvim_create_user_command(M.config.cmd, function()
        require("diffselect").open()
      end, { force = true, desc = "Open a picker to select commits and diff them" })
    end
  end

  if M.config.keys then
    vim.keymap.set("n", M.config.keys, function()
      require("diffselect").open()
    end, { desc = "Open diffselect" })
  end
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
