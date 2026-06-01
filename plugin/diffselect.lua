local config = require("diffselect").config
if config.cmd then
  vim.api.nvim_create_user_command(config.cmd, function()
    require("diffselect").open()
  end, {
    force = true,
    desc = "Open a picker to select commits and diff them",
  })
end
