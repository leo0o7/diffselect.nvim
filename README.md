# diffselect.nvim

A Neovim plugin that uses fzf-lua to pick Git commits and open their diffs in diffview.nvim.

## Why

The existing [gitlogdiff.nvim](https://github.com/Salanoid/gitlogdiff.nvim) solves the same problem but uses a custom floating window UI with no fuzzy search and no preview integration.
This project replaces that UI with fzf-lua.

## Requirements

- Neovim >= 0.10 (uses `vim.system()` for async process execution)
- Git (must be on `$PATH`)
- [ibhagwan/fzf-lua](https://github.com/ibhagwan/fzf-lua)
- [sindrets/diffview.nvim](https://github.com/sindrets/diffview.nvim)

## Installation

With [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "leo0o7/diffselect.nvim",
  dependencies = {
    "ibhagwan/fzf-lua",
    "sindrets/diffview.nvim",
  },
  cmd = "DiffSelect",
  opts = { max_count = 300 },
}
```

With Neovim's built-in package manager:

```lua
vim.pack.add({
  "https://github.com/ibhagwan/fzf-lua",
  "https://github.com/sindrets/diffview.nvim",
  "https://github.com/leo0o7/diffselect.nvim",
})

require("diffselect").setup({ max_count = 300 })
```

## Configuration

Pass options through your plugin manager or call `setup()` directly:

```lua
require("diffselect").setup({
  max_count = 300,
  cmd = "DiffSelect",
  keys = "<leader>ds",
})
```

Defaults:

```lua
{
  max_count = 300,
  cmd = "DiffSelect",
  keys = "<leader>ds",
  preview_single = "git show --color=always --stat {1}",
  preview_range = "git diff --color=always --stat {1}^..{1}",
  prompt_start = "Start commit> ",
  prompt_end = "End commit> ",
  diff = function(hashes)
    -- Opens DiffviewOpen for the selected commit or range.
  end,
}
```

Options:

- `max_count`: number of recent commits fetched with `git log --max-count`.
- `cmd`: user command name. Default creates `:DiffSelect`. Set to `false` to avoid creating a command when `setup()` runs.
- `keys`: normal-mode mapping that opens the picker. Default is `<leader>ds`. Set to `false` to avoid creating a mapping.
- `preview_single`: fzf-lua preview command for the first picker. `{1}` is the hovered commit hash.
- `preview_range`: fzf-lua preview command for the second picker. The first `{1}` is replaced with the selected start hash before the picker opens; the remaining `{1}` is handled by fzf-lua as the hovered end hash.
- `diff`: function called with the selected hashes. It receives one hash for a single-commit diff, or two hashes for a range.
- `prompt_start`: prompt text for the first picker.
- `prompt_end`: prompt text for the second picker.

Example custom diff function:

```lua
require("diffselect").setup({
  diff = function(hashes)
    if #hashes == 0 then
      return
    end

    if #hashes == 1 then
      vim.cmd("DiffviewOpen " .. hashes[1] .. "^.." .. hashes[1])
    else
      vim.cmd("DiffviewOpen " .. hashes[1] .. "^.." .. hashes[#hashes])
    end
  end,
})
```

## Usage

Run `:DiffSelect`.

Two pickers open in sequence:

1. **Picker 1** shows recent commits (hash + subject) with a preview of `git show --stat <hash>`. Pick a start commit.
2. **Picker 2** shows commits from that point backward, with a preview of `git diff --stat <start>^..<hovered>`. Pick an end commit.

If you pick two different commits, `DiffviewOpen` opens with the range between them. If you pick the same commit twice, it diffs against its parent. Pressing Esc on Picker 2 cancels with no action.

## Project status

Early stage but working. The two core flows (single-commit diff and range diff) are implemented and tested.

The plugin is intentionally small.

## Attribution

Inspired from [Salanoid/gitlogdiff.nvim](https://github.com/Salanoid/gitlogdiff.nvim).
