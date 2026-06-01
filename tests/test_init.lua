local T = MiniTest.new_set()

local function reset_config()
  local diffselect = require("diffselect")
  diffselect.setup({ max_count = 300 })
end

T["setup()"] = function()
  local diffselect = require("diffselect")
  diffselect.setup({ max_count = 100 })
  MiniTest.expect.equality(diffselect.config.max_count, 100)
end

T["config defaults"] = MiniTest.new_set()

T["config defaults"].before_each = function()
  reset_config()
end

T["config defaults"]["setup({}) leaves all defaults"] = function()
  local diffselect = require("diffselect")
  diffselect.setup({})

  MiniTest.expect.equality(diffselect.config.cmd, "DiffSelect")
  MiniTest.expect.equality(diffselect.config.keys, "<leader>ds")
  MiniTest.expect.equality(diffselect.config.preview_single, "git show --color=always --stat {1}")
  MiniTest.expect.equality(diffselect.config.preview_range, "git diff --color=always --stat {1}^..{1}")
  MiniTest.expect.equality(diffselect.config.prompt_start, "Start commit> ")
  MiniTest.expect.equality(diffselect.config.prompt_end, "End commit> ")
  MiniTest.expect.equality(type(diffselect.config.diff), "function")
end

T["config defaults"]["partial override leaves other fields at defaults"] = function()
  local diffselect = require("diffselect")
  diffselect.setup({ cmd = "MyDiffSelect" })

  MiniTest.expect.equality(diffselect.config.cmd, "MyDiffSelect")
  MiniTest.expect.equality(diffselect.config.max_count, 300)
  MiniTest.expect.equality(diffselect.config.keys, "<leader>ds")
  MiniTest.expect.equality(diffselect.config.preview_single, "git show --color=always --stat {1}")
  MiniTest.expect.equality(diffselect.config.preview_range, "git diff --color=always --stat {1}^..{1}")
  MiniTest.expect.equality(diffselect.config.prompt_start, "Start commit> ")
  MiniTest.expect.equality(diffselect.config.prompt_end, "End commit> ")
  MiniTest.expect.equality(type(diffselect.config.diff), "function")
end

T["actions"] = MiniTest.new_set()

local original_cmd = vim.cmd
T["actions"].before_each = function()
  vim.cmd = function() end
end
T["actions"].after_each = function()
  vim.cmd = original_cmd
end

T["actions"]["show_selected() diffs single commit correctly"] = function()
  local actions = require("diffselect.actions")
  local cmds = {}
  vim.cmd = function(cmd)
    table.insert(cmds, cmd)
  end

  actions.show_selected({ "abc1234" })
  MiniTest.expect.equality(cmds[1], "DiffviewOpen abc1234^..abc1234")
end

T["actions"]["show_selected() diffs two commits correctly"] = function()
  local actions = require("diffselect.actions")
  local cmds = {}
  vim.cmd = function(cmd)
    table.insert(cmds, cmd)
  end

  actions.show_selected({ "older456", "newer123" })
  MiniTest.expect.equality(cmds[1], "DiffviewOpen older456^..newer123")
end

T["actions"]["show_selected() handles non-consecutive commits correctly"] = function()
  local actions = require("diffselect.actions")
  local cmds = {}
  vim.cmd = function(cmd)
    table.insert(cmds, cmd)
  end

  actions.show_selected({ "older789", "newer123" })
  MiniTest.expect.equality(cmds[1], "DiffviewOpen older789^..newer123")
end

T["log"] = MiniTest.new_set()

T["log"]["get_commits() parses git log correctly"] = function()
  local log = require("diffselect.log")
  local original_system = vim.system
  local original_schedule = vim.schedule

  vim.schedule = function(fn)
    fn()
  end
  vim.system = function(args, _, cb)
    cb({
      code = 0,
      stdout = "h1 2023-01-01 commit1\nh2 2023-01-02 commit2\n",
      stderr = "",
    })
    return {}
  end

  local result = nil
  log.get_commits(function(commits)
    result = commits
  end)

  MiniTest.expect.equality(result, { "h1 2023-01-01 commit1", "h2 2023-01-02 commit2" })

  vim.system = original_system
  vim.schedule = original_schedule
end

return T
