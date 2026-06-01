local T = MiniTest.new_set()

T["parse_hash() extracts hash from commit line"] = function()
  local picker = require("diffselect.picker")
  MiniTest.expect.equality(picker.parse_hash("abc1234 2023-01-01 Fix bug"), "abc1234")
  MiniTest.expect.equality(picker.parse_hash("deadbeef Another commit"), "deadbeef")
end

T["parse_hash() returns nil for empty line"] = function()
  local picker = require("diffselect.picker")
  MiniTest.expect.equality(picker.parse_hash(""), nil)
  MiniTest.expect.equality(picker.parse_hash("   "), nil)
end

T["confirm_action() dispatches to actions.show_selected()"] = function()
  local picker = require("diffselect.picker")
  local actions = require("diffselect.actions")

  local called_with = nil
  local original = actions.show_selected
  actions.show_selected = function(hashes)
    called_with = hashes
  end

  picker.confirm_action("abc1234 2023-01-01 Fix bug")
  MiniTest.expect.equality(called_with, { "abc1234" })

  actions.show_selected = original
end

T["confirm_action() handles nil input gracefully"] = function()
  local picker = require("diffselect.picker")
  MiniTest.expect.no_error(function()
    picker.confirm_action("")
  end)
end

T["get_newer_commits() includes start and newer commits"] = function()
  local picker = require("diffselect.picker")
  local commits = {
    "aaa new",
    "bbb middle",
    "ccc old",
    "ddd oldest",
  }

  local result = picker.get_newer_commits(commits, "bbb middle")
  MiniTest.expect.equality(result, { "aaa new", "bbb middle" })
end

T["get_newer_commits() returns only start when it is the newest"] = function()
  local picker = require("diffselect.picker")
  local commits = { "aaa", "bbb", "ccc" }

  local result = picker.get_newer_commits(commits, "aaa")
  MiniTest.expect.equality(result, { "aaa" })
end

T["get_newer_commits() returns all commits when start is the oldest"] = function()
  local picker = require("diffselect.picker")
  local commits = { "aaa", "bbb", "ccc" }

  local result = picker.get_newer_commits(commits, "ccc")
  MiniTest.expect.equality(result, { "aaa", "bbb", "ccc" })
end

T["get_newer_commits() returns empty for missing start line"] = function()
  local picker = require("diffselect.picker")
  local commits = { "aaa", "bbb", "ccc" }

  local result = picker.get_newer_commits(commits, "zzz")
  MiniTest.expect.equality(result, {})
end

T["range_confirm_action() dispatches with both hashes"] = function()
  local picker = require("diffselect.picker")
  local actions = require("diffselect.actions")

  local called_with = nil
  local original = actions.show_selected
  actions.show_selected = function(hashes)
    called_with = hashes
  end

  picker.range_confirm_action("abc1234 2023-01-01 Start", "def5678 2023-01-02 End")
  MiniTest.expect.equality(called_with, { "abc1234", "def5678" })

  actions.show_selected = original
end

T["range_confirm_action() dispatches with same hash for identical lines"] = function()
  local picker = require("diffselect.picker")
  local actions = require("diffselect.actions")

  local called_with = nil
  local original = actions.show_selected
  actions.show_selected = function(hashes)
    called_with = hashes
  end

  picker.range_confirm_action("abc1234 2023-01-01 Same", "abc1234 2023-01-01 Same")
  MiniTest.expect.equality(called_with, { "abc1234", "abc1234" })

  actions.show_selected = original
end

T["range_confirm_action() handles empty line gracefully"] = function()
  local picker = require("diffselect.picker")
  MiniTest.expect.no_error(function()
    picker.range_confirm_action("", "")
  end)
end

local mock_fzf = { fzf_exec = function() end }
package.loaded["fzf-lua"] = mock_fzf

T["picker config"] = MiniTest.new_set()

T["picker config"].before_each = function()
  local diffselect = require("diffselect")
  diffselect.setup({})
end

local function capture_fzf_calls()
  local calls = {}
  mock_fzf.fzf_exec = function(items, opts)
    table.insert(calls, { items = items, prompt = opts.prompt, preview = opts.preview })
  end
  return calls
end

T["picker config"]["open() uses configured preview_single and prompt_start"] = function()
  local picker = require("diffselect.picker")
  local calls = capture_fzf_calls()

  picker.open({ "abc 2023-01-01 fix", "def 2023-01-02 feat" })
  MiniTest.expect.equality(#calls, 1)
  MiniTest.expect.equality(calls[1].prompt, "Start commit> ")
  MiniTest.expect.equality(calls[1].preview, "git show --color=always --stat {1}")
end

T["picker config"]["open() uses custom preview_single after setup"] = function()
  local picker = require("diffselect.picker")
  local diffselect = require("diffselect")
  local calls = capture_fzf_calls()

  diffselect.setup({ preview_single = "delta {1}", prompt_start = "Pick start> " })
  picker.open({ "abc" })
  MiniTest.expect.equality(#calls, 1)
  MiniTest.expect.equality(calls[1].prompt, "Pick start> ")
  MiniTest.expect.equality(calls[1].preview, "delta {1}")
end

T["picker config"]["open_picker2() uses configured preview_range and prompt_end"] = function()
  local picker = require("diffselect.picker")
  local calls = capture_fzf_calls()

  picker.open_picker2({ "abc start", "def middle", "ghi end" }, "abc start")
  MiniTest.expect.equality(#calls, 1)
  MiniTest.expect.equality(calls[1].prompt, "End commit> ")
  MiniTest.expect.equality(calls[1].preview, "git diff --color=always --stat abc^..{1}")
end

T["picker config"]["open_picker2() uses custom preview_range after setup"] = function()
  local picker = require("diffselect.picker")
  local diffselect = require("diffselect")
  local calls = capture_fzf_calls()

  diffselect.setup({ preview_range = "my-cmd {1}", prompt_end = "Pick end> " })
  picker.open_picker2({ "abc start", "def middle" }, "abc start")
  MiniTest.expect.equality(#calls, 1)
  MiniTest.expect.equality(calls[1].prompt, "Pick end> ")
  MiniTest.expect.equality(calls[1].preview, "my-cmd abc")
end

return T
