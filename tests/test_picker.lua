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

return T
