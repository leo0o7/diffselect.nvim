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

```lua
-- lazy.nvim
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

`max_count` controls how many recent commits are fetched. Default is 300.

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
