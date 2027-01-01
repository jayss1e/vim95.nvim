-- Two palettes: "night" is calmer, for long hours. "edit" is the original bright blue of MS-DOS EDIT.
local M = {}

M.palettes = {
    night = {
        bg = "#0e0f42", dark = "#090a2e", line = "#17194f", dim = "#2a2d6b", faint = "#4a4e8c", muted = "#7579b0", soft = "#a9acc6", fg = "#c9cbd9",
        pink = "#d3a3cf", red = "#e08a8a", cyan = "#8fcbd6", green = "#8fc49a", yellow = "#e0d08c", orange = "#dcab7c",
        grey = "#a9abb5", navy = "#1b1d5c", white = "#e4e4ec",
    },
    edit = {
        bg = "#0000a8", dark = "#000080", line = "#000080", dim = "#2a2ac4", faint = "#5555ff", muted = "#8c8ce8", soft = "#c0c0c0", fg = "#dcdcdc",
        pink = "#ff8cff", red = "#ff7070", cyan = "#55ffff", green = "#55ff55", yellow = "#ffff55", orange = "#ffb050",
        grey = "#c0c0c0", navy = "#000080", white = "#ffffff",
    },
}

local function groups(p)
    local BLACK, WINE = "#000000", "#8c0000"
    local grey, chosen = { fg = BLACK, bg = p.grey }, { fg = p.white, bg = p.navy }
    local title = { fg = p.white, bg = p.navy, bold = true }
    local g = {
        Normal = { fg = p.fg, bg = p.bg }, NormalNC = { link = "Normal" }, EndOfBuffer = { fg = p.dim }, NonText = { fg = p.faint }, Whitespace = { fg = p.dim }, SpecialKey = { fg = p.faint }, Conceal = { fg = p.cyan },
        Cursor = { fg = p.bg, bg = p.white }, CursorLine = { bg = p.line }, CursorColumn = { bg = p.line }, ColorColumn = { bg = p.line },
        LineNr = { fg = p.muted }, CursorLineNr = { fg = p.yellow, bold = true }, SignColumn = { fg = p.muted }, FoldColumn = { fg = p.muted }, Folded = { fg = p.cyan, bg = p.line },
        Visual = { fg = p.bg, bg = p.grey }, Search = { fg = BLACK, bg = p.cyan }, CurSearch = { fg = BLACK, bg = p.yellow }, IncSearch = { fg = BLACK, bg = p.yellow }, MatchParen = { fg = BLACK, bg = p.cyan },
        WinSeparator = { fg = p.white }, WinBar = { bg = p.bg }, WinBarNC = { bg = p.bg }, StatusLine = { fg = p.grey, bg = p.navy }, StatusLineNC = { fg = p.soft, bg = p.dark },
        TabLine = grey, TabLineFill = grey, TabLineSel = chosen, QuickFixLine = chosen, WildMenu = chosen, Directory = { fg = p.cyan }, Title = { fg = p.yellow, bold = true },
        NormalFloat = grey, FloatBorder = grey, FloatTitle = title, FloatFooter = title, Pmenu = grey, PmenuSel = chosen, PmenuMatch = { fg = WINE, bg = p.grey }, PmenuMatchSel = { fg = p.yellow, bg = p.navy }, PmenuSbar = { bg = p.grey }, PmenuThumb = { bg = p.navy },
        ErrorMsg = { fg = p.red, bold = true }, WarningMsg = { fg = p.orange }, MoreMsg = { fg = p.green }, ModeMsg = { fg = p.white }, Question = { fg = p.cyan },
        Comment = { fg = p.green }, Constant = { fg = p.pink }, String = { fg = p.yellow }, Character = { fg = p.yellow }, Number = { fg = p.pink }, Boolean = { fg = p.pink }, Identifier = { fg = p.fg }, Function = { fg = p.cyan },
        Statement = { fg = p.white, bold = true }, Operator = { fg = p.soft }, PreProc = { fg = p.orange }, Type = { fg = p.cyan }, Special = { fg = p.orange }, Delimiter = { fg = p.soft }, Underlined = { fg = p.cyan, underline = true }, Error = { fg = p.red }, Todo = { fg = BLACK, bg = p.yellow },
        ["@variable"] = { fg = p.fg }, ["@variable.builtin"] = { fg = p.pink }, ["@property"] = { fg = p.fg }, ["@constructor"] = { fg = p.cyan }, ["@markup.heading"] = { fg = p.yellow, bold = true }, ["@markup.raw"] = { fg = p.green }, ["@markup.link"] = { fg = p.cyan },
        ["@markup.strong"] = { bold = true }, ["@markup.italic"] = { italic = true }, ["@tag"] = { fg = p.white, bold = true }, ["@tag.attribute"] = { fg = p.cyan },
        DiffAdd = { bg = "#14503a" }, DiffDelete = { fg = p.red, bg = p.dark }, DiffChange = { bg = p.dim }, DiffText = { fg = BLACK, bg = p.cyan }, Added = { fg = p.green }, Changed = { fg = p.yellow }, Removed = { fg = p.red },
        SpellBad = { undercurl = true, sp = p.red }, SpellCap = { undercurl = true, sp = p.yellow }, SpellLocal = { undercurl = true, sp = p.cyan }, SpellRare = { undercurl = true, sp = p.pink },
        -- plugins
        FzfLuaNormal = grey, FzfLuaBorder = grey, FzfLuaTitle = title, FzfLuaPreviewTitle = title, FzfLuaPreviewNormal = { fg = p.fg, bg = p.navy }, FzfLuaPreviewBorder = { fg = p.grey, bg = p.navy },
        FzfLuaDirPart = { fg = "#505050" }, FzfLuaFilePart = { fg = BLACK }, FzfLuaLivePrompt = { fg = BLACK }, FzfLuaFzfMatch = { fg = WINE }, FzfLuaHeaderText = { fg = WINE }, FzfLuaHeaderBind = { fg = p.navy }, FzfLuaPathLineNr = { fg = "#006000" }, FzfLuaPathColNr = { fg = p.navy },
        TelescopeNormal = grey, TelescopeBorder = grey, TelescopeSelection = chosen, TelescopeMatching = { fg = WINE, bold = true }, TelescopeTitle = title, TelescopePreviewNormal = { fg = p.fg, bg = p.navy },
        WhichKeyNormal = grey, WhichKeyBorder = grey, WhichKeyDesc = grey, WhichKeySeparator = grey, WhichKeyTitle = title, WhichKey = { fg = WINE, bg = p.grey, bold = true }, WhichKeyGroup = { fg = p.navy, bg = p.grey },
        BlinkCmpMenu = grey, BlinkCmpMenuBorder = grey, BlinkCmpMenuSelection = chosen, BlinkCmpLabelMatch = { fg = WINE, bold = true }, BlinkCmpKind = { fg = p.navy }, BlinkCmpDoc = { fg = p.fg, bg = p.navy }, BlinkCmpDocBorder = { fg = p.grey, bg = p.navy }, CmpItemAbbrMatch = { fg = WINE, bold = true },
        texCmd = { fg = p.white, bold = true }, texCmdEnv = { link = "texCmd" }, texCmdMathEnv = { link = "texCmd" }, texEnvArgName = { fg = p.yellow }, texMathEnvArgName = { fg = p.yellow }, texArg = { fg = p.yellow }, texComment = { fg = p.green },
        texMathZone = { fg = p.cyan }, texMathCmd = { fg = p.cyan }, texMathSymbol = { fg = p.cyan }, texMathDelim = { fg = p.white }, texMathDelimZone = { fg = p.pink }, texPartArgTitle = { fg = p.yellow, bold = true }, texRefArg = { fg = p.pink },
        -- this plugin
        Vim95Menu = grey, Vim95Hotkey = { fg = WINE, bg = p.grey, bold = true }, Vim95Box = grey, Vim95Chosen = chosen, Vim95Shadow = { bg = BLACK }, Vim95Rule = { fg = p.white, bg = p.bg },
        Vim95Title = { fg = p.navy, bg = p.grey, bold = true }, Vim95TitleNC = { fg = p.grey, bg = p.navy }, Vim95Gap = { fg = p.grey, bg = p.navy }, Vim95Normal = { fg = BLACK, bg = p.cyan, bold = true }, Vim95Insert = { fg = BLACK, bg = p.yellow, bold = true }, Vim95Visual = { fg = BLACK, bg = p.pink, bold = true },
        Vim95Text = { fg = p.fg }, Vim95Bright = { fg = p.white }, Vim95Dots = { fg = p.faint }, Vim95Key = { fg = p.yellow, bold = true }, Vim95Path = { fg = p.cyan },
    }
    for n, c in pairs({ Error = p.red, Warn = p.orange, Info = p.cyan, Hint = p.soft, Ok = p.green }) do
        g["Diagnostic" .. n], g["DiagnosticUnderline" .. n] = { fg = c }, { undercurl = true, sp = c }
    end
    for n, c in pairs({ Error = WINE, Warn = "#804000", Info = p.navy, Hint = "#006060", Ok = "#006000" }) do g["DiagnosticFloating" .. n] = { fg = c, bg = p.grey } end
    return g
end

function M.load(style)
    local p = M.palettes[style] or M.palettes.night
    vim.cmd("highlight clear")
    vim.o.termguicolors, vim.o.background = true, "dark"
    vim.g.colors_name = style == "edit" and "vim95-edit" or "vim95"
    for name, v in pairs(groups(p)) do vim.api.nvim_set_hl(0, name, v) end
    local ansi = { "#000000", p.red, p.green, p.yellow, p.cyan, p.pink, p.cyan, p.grey, p.muted, p.red, p.green, p.yellow, p.cyan, p.pink, p.cyan, p.white }
    for i, c in ipairs(ansi) do vim.g["terminal_color_" .. (i - 1)] = c end
end

return M
