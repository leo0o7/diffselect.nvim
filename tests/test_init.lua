local T = MiniTest.new_set()

local function reset_config()
  local diffselect = require("diffselect")
  local preserved_diff = diffselect.config.diff
  diffselect.config = {
    max_count = 300,
    cmd = "DiffSelect",
    keys = "<leader>ds",
    diff = preserved_diff,
    preview_single = "git show --color=always --stat {1}",
    preview_range = "git diff --color=always --stat {1}^..{1}",
    prompt_start = "Start commit> ",
    prompt_end = "End commit> ",
  }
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

T["actions"]["show_selected() diffs single commit via config.diff"] = function()
  local diffselect = require("diffselect")
  local actions = require("diffselect.actions")
  local called_with = nil
  local original = diffselect.config.diff
  diffselect.config.diff = function(hashes)
    called_with = hashes
  end

  actions.show_selected({ "abc1234" })
  MiniTest.expect.equality(#called_with, 1)
  MiniTest.expect.equality(called_with[1], "abc1234")

  diffselect.config.diff = original
end

T["actions"]["show_selected() diffs two commits via config.diff"] = function()
  local diffselect = require("diffselect")
  local actions = require("diffselect.actions")
  local called_with = nil
  local original = diffselect.config.diff
  diffselect.config.diff = function(hashes)
    called_with = hashes
  end

  actions.show_selected({ "older456", "newer123" })
  MiniTest.expect.equality(called_with, { "older456", "newer123" })

  diffselect.config.diff = original
end

T["actions"]["show_selected() delegates empty list to config.diff"] = function()
  local diffselect = require("diffselect")
  local actions = require("diffselect.actions")
  local called_with = nil
  local original = diffselect.config.diff
  diffselect.config.diff = function(hashes)
    called_with = hashes
  end

  actions.show_selected({})
  MiniTest.expect.equality(called_with, {})

  diffselect.config.diff = original
end

T["actions"]["show_selected() passes all hashes through"] = function()
  local diffselect = require("diffselect")
  local actions = require("diffselect.actions")
  local called_with = nil
  local original = diffselect.config.diff
  diffselect.config.diff = function(hashes)
    called_with = hashes
  end

  actions.show_selected({ "h1", "h2", "h3" })
  MiniTest.expect.equality(called_with, { "h1", "h2", "h3" })

  diffselect.config.diff = original
end

T["default diff function"] = MiniTest.new_set()

T["default diff function"].before_each = function()
  reset_config()
end

T["default diff function"]["produces DiffviewOpen for single commit"] = function()
  local diffselect = require("diffselect")
  local cmds = {}
  local original_cmd = vim.cmd
  vim.cmd = function(cmd)
    table.insert(cmds, cmd)
  end

  diffselect.config.diff({ "abc1234" })
  MiniTest.expect.equality(cmds[1], "DiffviewOpen abc1234^..abc1234")

  vim.cmd = original_cmd
end

T["default diff function"]["produces DiffviewOpen for range"] = function()
  local diffselect = require("diffselect")
  local cmds = {}
  local original_cmd = vim.cmd
  vim.cmd = function(cmd)
    table.insert(cmds, cmd)
  end

  diffselect.config.diff({ "older", "newer" })
  MiniTest.expect.equality(cmds[1], "DiffviewOpen older^..newer")

  vim.cmd = original_cmd
end

T["default diff function"]["shows info notification for empty hashes"] = function()
  local diffselect = require("diffselect")
  local notifications = {}
  local original_notify = vim.notify
  vim.notify = function(msg, level)
    table.insert(notifications, { msg = msg, level = level })
  end

  diffselect.config.diff({})
  MiniTest.expect.equality(#notifications, 1)
  MiniTest.expect.equality(notifications[1].msg, "No commits selected")
  MiniTest.expect.equality(notifications[1].level, vim.log.levels.INFO)

  vim.notify = original_notify
end

T["custom diff function"] = MiniTest.new_set()

T["custom diff function"].before_each = function()
  reset_config()
end

T["custom diff function"]["setup overrides default diff"] = function()
  local diffselect = require("diffselect")
  local called_with = nil
  diffselect.setup({
    diff = function(hashes)
      called_with = hashes
    end,
  })

  diffselect.config.diff({ "x", "y" })
  MiniTest.expect.equality(called_with, { "x", "y" })
end

T["command registration"] = MiniTest.new_set()

T["command registration"]["setup with custom cmd deletes old and creates new"] = function()
  local diffselect = require("diffselect")
  local creates = {}
  local deletes = {}
  local orig_create = vim.api.nvim_create_user_command
  local orig_del = vim.api.nvim_del_user_command

  diffselect.setup({ cmd = "DiffSelect" })
  diffselect.setup({ max_count = 300, cmd = "DiffSelect" })

  vim.api.nvim_create_user_command = function(name, handler, opts)
    table.insert(creates, { name = name, desc = opts.desc })
  end
  vim.api.nvim_del_user_command = function(name)
    table.insert(deletes, name)
  end

  diffselect.setup({ cmd = "MyDiffSelect" })
  MiniTest.expect.equality(#deletes, 1)
  MiniTest.expect.equality(deletes[1], "DiffSelect")
  MiniTest.expect.equality(#creates, 1)
  MiniTest.expect.equality(creates[1].name, "MyDiffSelect")

  diffselect.setup({ max_count = 300, cmd = "DiffSelect" })

  vim.api.nvim_create_user_command = orig_create
  vim.api.nvim_del_user_command = orig_del
end

T["command registration"]["setup with cmd=false deletes and skips create"] = function()
  local diffselect = require("diffselect")
  local creates = {}
  local deletes = {}
  local orig_create = vim.api.nvim_create_user_command
  local orig_del = vim.api.nvim_del_user_command

  diffselect.setup({ cmd = "DiffSelect" })
  diffselect.setup({ max_count = 300, cmd = "DiffSelect" })

  vim.api.nvim_create_user_command = function(name, handler, opts)
    table.insert(creates, { name = name, desc = opts.desc })
  end
  vim.api.nvim_del_user_command = function(name)
    table.insert(deletes, name)
  end

  MiniTest.expect.equality(diffselect.config.cmd, "DiffSelect", "config.cmd should be DiffSelect before setup")
  diffselect.setup({ cmd = false })
  MiniTest.expect.equality(#deletes, 1, ("should have deleted one command, got %d"):format(#deletes))
  MiniTest.expect.equality(deletes[1], "DiffSelect", ("should have deleted DiffSelect, got %s"):format(tostring(deletes[1])))
  MiniTest.expect.equality(#creates, 0, "should not have created any command")

  diffselect.setup({ max_count = 300, cmd = "DiffSelect" })

  vim.api.nvim_create_user_command = orig_create
  vim.api.nvim_del_user_command = orig_del
end

T["command registration"]["setup with same cmd does not recreate"] = function()
  local diffselect = require("diffselect")
  local creates = {}
  local orig_create = vim.api.nvim_create_user_command

  diffselect.setup({ cmd = "DiffSelect" })
  diffselect.setup({ max_count = 300, cmd = "DiffSelect" })

  vim.api.nvim_create_user_command = function(name, handler, opts)
    table.insert(creates, { name = name, desc = opts.desc })
  end

  diffselect.setup({ cmd = "DiffSelect" })
  MiniTest.expect.equality(#creates, 0, "should not have created a command with same name")

  vim.api.nvim_create_user_command = orig_create
end

T["keymap"] = MiniTest.new_set()

T["keymap"]["setup with keys creates keymap with correct args"] = function()
  local diffselect = require("diffselect")
  local calls = {}
  local orig_keymap_set = vim.keymap.set
  local orig_cmd = vim.api.nvim_create_user_command
  vim.api.nvim_create_user_command = function() end

  diffselect.setup({ cmd = "DiffSelect" })
  diffselect.setup({ max_count = 300, cmd = "DiffSelect" })

  vim.keymap.set = function(mode, lhs, handler, opts)
    table.insert(calls, { mode = mode, lhs = lhs, desc = opts.desc, handler = handler })
  end

  diffselect.setup({ keys = "<leader>gc" })
  MiniTest.expect.equality(#calls, 1)
  MiniTest.expect.equality(calls[1].mode, "n")
  MiniTest.expect.equality(calls[1].lhs, "<leader>gc")
  MiniTest.expect.equality(calls[1].desc, "Open diffselect")

  -- Verify the handler calls open()
  local open_called = false
  local orig_open = diffselect.open
  diffselect.open = function()
    open_called = true
  end
  calls[1].handler()
  MiniTest.expect.equality(open_called, true)
  diffselect.open = orig_open

  vim.keymap.set = orig_keymap_set
  vim.api.nvim_create_user_command = orig_cmd
end

T["keymap"]["setup with keys=false does not create keymap"] = function()
  local diffselect = require("diffselect")
  local calls = {}
  local orig_keymap_set = vim.keymap.set
  local orig_cmd = vim.api.nvim_create_user_command
  vim.api.nvim_create_user_command = function() end

  diffselect.setup({ cmd = "DiffSelect" })
  diffselect.setup({ max_count = 300, cmd = "DiffSelect" })

  vim.keymap.set = function(mode, lhs, handler, opts)
    table.insert(calls, { mode = mode, lhs = lhs })
  end

  diffselect.setup({ keys = false })
  MiniTest.expect.equality(#calls, 0)

  vim.keymap.set = orig_keymap_set
  vim.api.nvim_create_user_command = orig_cmd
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
