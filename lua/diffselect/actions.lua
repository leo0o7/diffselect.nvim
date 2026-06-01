local M = {}

function M.show_selected(hashes)
  require("diffselect").config.diff(hashes)
end

return M
