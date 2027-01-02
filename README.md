# vim95.nvim

Neovim as MS-DOS EDIT on a Japanese Windows 95. [Léeme en español](README.es.md)

![Start screen](screenshots/start.png)

| Night colours | Original blue |
| --- | --- |
| ![Menu](screenshots/menu.png) | ![Edit](screenshots/edit.png) |

- Two colorschemes: `vim95`, calmer for long hours, and `vim95-edit`, the bright blue of EDIT.
- Menu bar with drop-down menus, by mouse or with `Alt` + the red letter.
- Function keys at the bottom, also clickable, and a centred title on every window.
- Start screen with the spinning flag. Real images in kitty, coloured characters in other terminals.
- No dependencies. The menus use fzf-lua, telescope, snacks.picker or mini.pick if you have one.

## Install

Made and tested on Neovim 0.13, on Linux. It needs a terminal with true colour and a font with Japanese characters. The screenshots use JF Dot Shinonome Gothic.

With `vim.pack`:

```lua
vim.pack.add({ "https://github.com/jayss1e/vim95.nvim" })
require("vim95").setup()
```

With lazy.nvim:

```lua
{ "jayss1e/vim95.nvim", lazy = false, priority = 1000, opts = {} }
```

If you already have a statusline, tabline or dashboard plugin, turn it off, or turn off that part here.

## Options

These are the defaults:

```lua
require("vim95").setup({
    style = "night",  -- "night" or "edit"
    lang = "en",      -- "en" or "es", menu titles are always in Japanese
    start = true,     -- start screen when Neovim opens without files
    menu = true,      -- menu bar, replaces the tabline
    status = true,    -- mode and function keys, replaces the statusline
    titles = true,    -- file name on top of every window, replaces the winbar
    keys = true,      -- F1 to F10 and Alt+letter
    images = true,    -- real images in kitty
    turns = 3,        -- turns of the flag, 0 to keep it still
})
```

`:Vim95 start`, `:Vim95 night` and `:Vim95 edit` open the start screen and change the colours. Changing to another colorscheme removes the bars.

## Keys

| Key | Action | Key | Action |
| --- | --- | --- | --- |
| F1 ヘルプ | key mappings | F6 窓 | next window |
| F2 保存 | save | F7 注釈 | comment |
| F3 検索 | find | F8 作成 | `:make`, or VimTeX in `.tex` files |
| F4 置換 | replace | F10 終了 | exit |
| F5 開く | open file | Alt+F, E, S, V, H | menus |

Keys you have already mapped before `setup()` are left alone. With VimTeX installed there is also a LaTeX menu, on Alt+L.

Images are not used inside tmux or over SSH, where the flag is drawn with characters.

For the whole desktop, see [niri-win95-jp](https://github.com/jayss1e/niri-win95-jp).

## Credits

See [CREDITS.md](CREDITS.md). Code under the GPL-3.0. This project is not affiliated with Microsoft, NEC or Neovim.
