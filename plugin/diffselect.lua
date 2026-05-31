vim.api.nvim_create_user_command("DiffSelect", function()
  require("diffselect").open()
end, {
  force = true,
  desc = "Open a picker to select commits and diff them",
})
