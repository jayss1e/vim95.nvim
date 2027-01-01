-- Menu bar, window titles and function keys.
local A = require("vim95.actions")
local M, width, on = {}, vim.api.nvim_strwidth, nil
local group = vim.api.nvim_create_augroup("Vim95Bars", { clear = true })

local menus, fkeys = {}, {}
local function build()
    local t = require("vim95").text()
    menus = {
        { "ファイル", "F", { { t.new, "", A.new }, { t.open, "F5", A.files }, { t.recent, "", A.recent }, { t.save, "F2", A.save }, { t.exit, "F10", A.exit } } },
        { "編集", "E", { { t.undo, "u", A.undo }, { t.redo, "Ctrl+R", A.redo }, { t.comment, "F7", A.comment }, { t.replace, "F4", A.replace }, { t.spell, "", A.spell } } },
        { "検索", "S", { { t.find, "F3", A.find }, { t.grep, "", A.grep }, { t.buffers, "", A.buffers } } },
        { "表示", "V", { { t.start, "", A.start }, { t.night, "", A.night }, { t.edit, "", A.edit } } },
    }
    if A.has_tex() then menus[#menus + 1] = { "LaTeX", "L", { { t.compile, "F8", A.build }, { t.pdf, "", A.pdf }, { t.toc, "", A.toc }, { t.errors, "", A.errors } } } end
    menus[#menus + 1] = { "ヘルプ", "H", { { t.keys, "F1", A.keys }, { t.help, "", A.help } } }
    fkeys = { { 1, "ヘルプ", A.keys }, { 2, "保存", A.save }, { 3, "検索", A.find }, { 4, "置換", A.replace }, { 5, "開く", A.files }, { 6, "窓", A.window }, { 7, "注釈", A.comment }, { 8, "作成", A.build }, { 10, "終了", A.exit } }
end

-- Drop-down menu with its black shadow
local opened
local function close()
    local o = opened
    opened = nil
    for _, w in ipairs(o or {}) do if vim.api.nvim_win_is_valid(w) then pcall(vim.api.nvim_win_close, w, true) end end
end
function M.open(i)
    close()
    if vim.fn.mode() ~= "n" then vim.cmd.stopinsert() end
    local m, col, w, lines = menus[i], 1, 0, {}
    for j = 1, i - 1 do col = col + width(menus[j][1]) + 5 end
    for _, q in ipairs(m[3]) do w = math.max(w, width(q[1]) + width(q[2]) + 5) end
    for k, q in ipairs(m[3]) do lines[k] = " " .. q[1] .. (" "):rep(w - 2 - width(q[1]) - width(q[2])) .. q[2] .. " " end
    col = math.max(0, math.min(col, vim.o.columns - w - 4))
    local function window(l, enter, o)
        local b = vim.api.nvim_create_buf(false, true)
        vim.api.nvim_buf_set_lines(b, 0, -1, false, l)
        vim.bo[b].bufhidden, vim.bo[b].modifiable = "wipe", false
        return vim.api.nvim_open_win(b, enter, vim.tbl_extend("force", { relative = "editor", style = "minimal" }, o)), b
    end
    local shadow = window({ "" }, false, { row = 2, col = col + 2, width = w + 2, height = #lines + 2, border = "none", focusable = false, zindex = 70 })
    vim.wo[shadow].winhighlight = "NormalFloat:Vim95Shadow"
    local win, buf = window(lines, true, { row = 1, col = col, width = w, height = #lines, border = "single", zindex = 71 })
    vim.wo[win].winhighlight, vim.wo[win].cursorline = "NormalFloat:Vim95Box,FloatBorder:Vim95Box,CursorLine:Vim95Chosen", true
    opened = { shadow, win }
    local function map(k, f) vim.keymap.set("n", k, f, { buffer = buf, nowait = true, silent = true }) end
    local function choose() local q = m[3][vim.fn.line(".")] close() vim.schedule(q[3]) end
    map("<CR>", choose)
    map("<LeftRelease>", function() if vim.fn.getmousepos().winid == win then choose() end end)
    for _, k in ipairs({ "<Esc>", "q" }) do map(k, close) end
    for _, k in ipairs({ "l", "<Right>" }) do map(k, function() M.open(i % #menus + 1) end) end
    for _, k in ipairs({ "h", "<Left>" }) do map(k, function() M.open((i - 2) % #menus + 1) end) end
    vim.api.nvim_create_autocmd("WinLeave", { buffer = buf, once = true, callback = function() vim.schedule(function() if opened and opened[2] == win then close() end end) end })
end

-- Called by the bars, so they have to be global
_G.Vim95Click = function(i) vim.schedule(function() M.open(i) end) end
_G.Vim95Press = function(n) for _, k in ipairs(fkeys) do if k[1] == n then vim.schedule(k[3]) end end end
_G.Vim95Menu = function()
    local s, n = "%#Vim95Menu# ", vim.fn.tabpagenr("$")
    for i, m in ipairs(menus) do s = s .. ("%%%d@v:lua.Vim95Click@ %s(%%#Vim95Hotkey#%s%%#Vim95Menu#) %%X"):format(i, m[1], m[2]) end
    s = s .. "%="
    if n > 1 then for i = 1, n do s = s .. ("%%%dT%s %d %%T%%#Vim95Menu#"):format(i, i == vim.fn.tabpagenr() and "%#Vim95Chosen#" or "", i) end end
    return s .. " Vim 95 "
end
_G.Vim95Title = function()
    local w = vim.g.statusline_winid
    local b = vim.api.nvim_win_get_buf(w)
    local n = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(b), ":t")
    n = " " .. (n == "" and "無題 (" .. require("vim95").text().untitled .. ")" or n) .. (vim.bo[b].modified and " ■" or "") .. " "
    local free = math.max(0, vim.api.nvim_win_get_width(w) - width(n))
    local left = math.floor(free / 2)
    return "%#Vim95Rule#" .. ("─"):rep(left) .. (w == vim.api.nvim_get_current_win() and "%#Vim95Title#" or "%#Vim95TitleNC#") .. n:gsub("%%", "%%%%") .. "%#Vim95Rule#" .. ("─"):rep(free - left)
end
local MODES = {
    n = { "標準 NORMAL", "Normal" }, i = { "挿入 INSERT", "Insert" }, v = { "選択 VISUAL", "Visual" }, V = { "選択 V-LINE", "Visual" }, ["\22"] = { "選択 V-BLOCK", "Visual" },
    c = { "命令 COMMAND", "Insert" }, R = { "置換 REPLACE", "Insert" }, s = { "選択 SELECT", "Visual" }, S = { "選択 S-LINE", "Visual" }, ["\19"] = { "選択 S-BLOCK", "Visual" }, t = { "端末 TERMINAL", "Insert" },
}
_G.Vim95Status = function()
    local m = MODES[vim.api.nvim_get_mode().mode:sub(1, 1)] or MODES.n
    local pos, diag = ("%d行 %d桁"):format(vim.fn.line("."), vim.fn.charcol(".")), ""
    local count = vim.diagnostic.count and vim.diagnostic.count(0) or {}
    if count[1] then diag = diag .. " ×" .. count[1] end
    if count[2] then diag = diag .. " !" .. count[2] end
    local room = vim.o.columns - width(m[1]) - width(pos) - width(diag) - 7
    local s = ("%%#Vim95%s# %s %%#Vim95Gap# "):format(m[2], m[1])
    for _, k in ipairs(fkeys) do
        local x = ("F%d %s"):format(k[1], k[2])
        room = room - width(x) - 3
        if room < 0 then break end
        s = s .. ("%%#Vim95Menu#%%%d@v:lua.Vim95Press@ %s %%X%%#Vim95Gap# "):format(k[1], x)
    end
    return s .. "%=" .. diag .. (" %%#Vim95%s# %s "):format(m[2], pos)
end

local WINBAR = "%!v:lua.Vim95Title()"
local function set_winbar(w, v) pcall(vim.api.nvim_set_option_value, "winbar", v, { win = w, scope = "local" }) end
local function titles()
    for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if vim.api.nvim_win_get_config(w).relative == "" then
            local v = vim.bo[vim.api.nvim_win_get_buf(w)].buftype == "" and WINBAR or ""
            if vim.wo[w].winbar ~= v and (v ~= "" or vim.wo[w].winbar == WINBAR) then set_winbar(w, v) end
        end
    end
end

function M.enable(o)
    if on then return end
    build()
    on = { keys = {}, old = { tabline = vim.o.tabline, showtabline = vim.o.showtabline, statusline = vim.o.statusline, laststatus = vim.o.laststatus, showmode = vim.o.showmode } }
    if o.menu then vim.o.tabline, vim.o.showtabline = "%!v:lua.Vim95Menu()", 2 end
    if o.status then vim.o.statusline, vim.o.laststatus, vim.o.showmode = "%!v:lua.Vim95Status()", 3, false end
    if o.titles then
        vim.api.nvim_create_autocmd({ "BufWinEnter", "WinNew", "TermOpen", "TabEnter", "FileType" }, { group = group, callback = function() vim.schedule(function() if on then titles() end end) end })
        titles()
    end
    if o.keys then
        local function map(modes, k, f, d)
            for _, m in ipairs(modes) do
                if vim.fn.maparg(k, m) == "" then vim.keymap.set(m, k, f, { silent = true, desc = d }) on.keys[#on.keys + 1] = { m, k } end
            end
        end
        if o.menu then for i, m in ipairs(menus) do map({ "n" }, "<M-" .. m[2]:lower() .. ">", function() M.open(i) end, "Menu " .. m[1]) end end
        for _, k in ipairs(fkeys) do map(k[1] == 7 and { "n", "x" } or { "n" }, "<F" .. k[1] .. ">", k[3], k[2]) end
        map({ "i" }, "<F2>", "<Cmd>write<CR>", "保存")
    end
end
function M.disable()
    if not on then return end
    close()
    vim.api.nvim_clear_autocmds({ group = group })
    for k, v in pairs(on.old) do vim.o[k] = v end
    for _, k in ipairs(on.keys) do pcall(vim.keymap.del, k[1], k[2]) end
    for _, w in ipairs(vim.api.nvim_list_wins()) do if vim.wo[w].winbar == WINBAR then set_winbar(w, "") end end
    on = nil
end

return M
