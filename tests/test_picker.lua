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

return T
