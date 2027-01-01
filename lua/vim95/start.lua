-- Start screen: the flag on the left, and on the right the title, a dialog that types itself and the menu.
local A, I = require("vim95.actions"), require("vim95.images")
local M = {}
local ns, ns_flag, ns_talk = vim.api.nvim_create_namespace("vim95_start"), vim.api.nvim_create_namespace("vim95_flag"), vim.api.nvim_create_namespace("vim95_talk")
local RIGHT, GAP, INSIDE = 42, 2, 38
local width = vim.api.nvim_strwidth
local laptop = vim.uv.fs_stat("/sys/class/power_supply/BAT0") and 2 or 1 -- half the frames on a laptop

-- Two rows of pixels per row of text
local function blocks(frame, colors)
    local rows = {}
    for y = 1, #frame, 2 do
        local row, a, b = {}, frame[y], frame[y + 1]
        for x = 1, #a do
            local u, v = colors[a:sub(x, x)], colors[b:sub(x, x)]
            local s, fg, bg = " ", nil, nil
            if u then s, fg, bg = "▀", u, v elseif v then s, fg = "▄", v end
            local last = row[#row]
            if last and last[2] == fg and last[3] == bg and vim.endswith(last[1], s) then last[1] = last[1] .. s else row[#row + 1] = { s, fg, bg } end
        end
        rows[#rows + 1] = row
    end
    return rows
end
local function paint(rows)
    return vim.tbl_map(function(row)
        return vim.tbl_map(function(c)
            if not c[2] then return { c[1], "Normal" } end
            local name = "Vim95Px" .. c[2]:sub(2) .. "_" .. (c[3] or "#"):sub(2)
            vim.api.nvim_set_hl(0, name, { fg = c[2], bg = c[3] })
            return { c[1], name }
        end, row)
    end, rows)
end

local function wrap(s)
    local r = { "" }
    for w in s:gmatch("%S+") do
        local t = r[#r] == "" and w or r[#r] .. " " .. w
        if width(t) <= INSIDE then r[#r] = t else r[#r + 1] = w end
    end
    return r
end
local function recent(n)
    local r = {}
    for _, f in ipairs(vim.v.oldfiles) do
        if #r == n then break end
        if not f:find("^%a+://") and vim.fn.filereadable(f) == 1 and not f:find(vim.env.VIMRUNTIME, 1, true) then
            local s = vim.fn.fnamemodify(f, ":~")
            if width(s) > RIGHT - 6 then s = "…/" .. vim.fn.fnamemodify(s, ":t") end
            if width(s) > RIGHT - 6 then s = vim.fn.strcharpart(s, 0, RIGHT - 7) .. "…" end
            r[#r + 1] = { f, s }
        end
    end
    return r
end

function M.open()
    local t, o = require("vim95").text(), require("vim95").options
    local win, buf = vim.api.nvim_get_current_win(), vim.api.nvim_get_current_buf()
    if vim.bo[buf].modified or vim.api.nvim_buf_get_name(buf) ~= "" then return vim.notify(t.no_start) end
    vim.bo[buf].buftype, vim.bo[buf].bufhidden, vim.bo[buf].swapfile, vim.bo[buf].buflisted, vim.bo[buf].filetype = "nofile", "wipe", false, false, "vim95start"
    local saved = {}
    for k, v in pairs({ number = false, relativenumber = false, signcolumn = "no", foldcolumn = "0", cursorline = false, wrap = false, list = false, spell = false, colorcolumn = "", statuscolumn = "", sidescrolloff = 0, scrolloff = 0, fillchars = "eob: " }) do
        saved[k] = vim.wo[win][k]
        vim.api.nvim_set_option_value(k, v, { win = win, scope = "local" })
    end
    local real = o.images and I.available()
    local items, col, talk, flag, timers = {}, 0, nil, nil, {}

    local function draw()
        local W, H = vim.api.nvim_win_get_width(win), vim.api.nvim_win_get_height(win)
        flag = nil
        for _, s in ipairs({ { 64, 32, "large" }, { 44, 22, "small" } }) do
            if not flag and W >= s[1] + GAP + RIGHT and H >= s[2] + 1 then flag = { w = s[1], h = s[2], name = s[3] } end
        end
        local rows, rec = {}, recent(3)
        items = {}
        local function add(r) rows[#rows + 1] = r or {} end
        local titled = H >= 24
        local title = real and I.title(42, 7) or paint(vim.deepcopy(require("vim95.blocks").title))
        if titled then
            for _ = 1, #title do add() end
            add({ { " NEC PC-9821", "Vim95Bright" }, { "  Neovim " .. tostring(vim.version()):match("^[%d.]+"), "Vim95Path" } })
            add()
        end
        talk = #rows + 1
        local name = " Microsoft Windows 95 "
        add({ { "┌─", "Vim95Bright" }, { name, "Vim95Title" }, { ("─"):rep(RIGHT - 3 - width(name)) .. "┐", "Vim95Bright" } })
        for _ = 1, 3 do add({ { "│" .. (" "):rep(RIGHT - 2) .. "│", "Vim95Bright" } }) end
        add({ { "└" .. ("─"):rep(RIGHT - 2) .. "┘", "Vim95Bright" } })
        add()
        for _, q in ipairs({ { "f", t.s_open, A.files }, { "r", t.s_recent, A.recent }, { "g", t.s_grep, A.grep }, { "n", t.s_new, A.new }, { "c", t.s_config, A.config }, { "q", t.s_exit, A.exit } }) do
            add({ { q[1] == "q" and " ■  " or " ►  ", "Vim95Path" }, { q[2], "Vim95Text" }, { " " .. ("·"):rep(RIGHT - 7 - width(q[2])) .. " ", "Vim95Dots" }, { q[1], "Vim95Key" } })
            items[#items + 1] = { row = #rows, key = q[1], run = q[3] }
        end
        if #rec > 0 and H >= #rows + #rec + 2 then
            add()
            for i, f in ipairs(rec) do
                add({ { " " .. i .. "  ", "Vim95Key" }, { f[2], "Vim95Path" } })
                items[#items + 1] = { row = #rows, key = tostring(i), run = function() vim.cmd.edit(vim.fn.fnameescape(f[1])) end }
            end
        end

        local total = math.max(#rows, flag and flag.h or 0)
        local top, skip = math.max(0, math.floor((H - total) / 2)), math.floor((total - #rows) / 2)
        local left = math.max(0, math.floor((W - RIGHT - (flag and flag.w + GAP or 0)) / 2))
        col = left + (flag and flag.w + GAP or 0)
        local lines, marks = {}, {}
        for y = 1, top + total do
            local r, s = rows[y - top - skip], ""
            if r and #r > 0 then
                s = (" "):rep(col)
                for _, c in ipairs(r) do marks[#marks + 1] = { y - 1, #s, #s + #c[1], c[2] } s = s .. c[1] end
            end
            lines[y] = s
        end
        vim.bo[buf].modifiable = true
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
        vim.bo[buf].modifiable, vim.bo[buf].modified = false, false
        for _, n in ipairs({ ns, ns_flag, ns_talk }) do vim.api.nvim_buf_clear_namespace(buf, n, 0, -1) end
        for _, m in ipairs(marks) do vim.api.nvim_buf_set_extmark(buf, ns, m[1], m[2], { end_col = m[3], hl_group = m[4] }) end
        local base = top + skip
        talk = base + talk
        for _, it in ipairs(items) do it.row = base + it.row end
        if titled then for y, r in ipairs(title) do vim.api.nvim_buf_set_extmark(buf, ns, base + y - 1, 0, { virt_text = r, virt_text_win_col = col }) end end
        if flag then flag.top, flag.left = top + math.floor((total - flag.h) / 2), left end
        vim.api.nvim_win_set_cursor(win, { items[1].row, col + 4 })
        vim.api.nvim_win_call(win, function() vim.fn.winrestview({ topline = 1, leftcol = 0 }) end)
    end

    local function put_flag(rows)
        vim.api.nvim_buf_clear_namespace(buf, ns_flag, 0, -1)
        for y, r in ipairs(rows) do vim.api.nvim_buf_set_extmark(buf, ns_flag, flag.top + y - 1, 0, { virt_text = r, virt_text_win_col = flag.left }) end
    end
    local function alive() return vim.api.nvim_win_is_valid(win) and vim.api.nvim_buf_is_valid(buf) and vim.api.nvim_win_get_buf(win) == buf end
    local function stop(k) if timers[k] then timers[k]:stop() timers[k]:close() timers[k] = nil end end
    local function every(k, ms, f)
        stop(k)
        local timer = assert(vim.uv.new_timer())
        timers[k] = timer
        timer:start(ms, ms, vim.schedule_wrap(function() if timers[k] == timer and alive() then f() end end))
    end
    local function spin()
        stop("flag")
        if real then
            I.show(flag and flag.w, flag and flag.h, o.turns)
            if flag then put_flag(I.flag(flag.w, flag.h)) end
        elseif flag then
            local B = require("vim95.blocks")
            local frames, ready, n = B[flag.name], {}, 0
            local function frame(i) ready[i] = ready[i] or paint(blocks(frames[i], B.colors)) return ready[i] end
            put_flag(frame(1))
            if o.turns > 0 then every("flag", 125 * laptop, function()
                n = n + laptop
                if n >= o.turns * #frames then put_flag(frame(1)) return stop("flag") end
                put_flag(frame(n % #frames + 1))
            end) end
        end
    end

    local h = tonumber(os.date("%H"))
    local said, which, shown, wait = wrap(t.hello[h < 6 and 1 or h < 12 and 2 or h < 19 and 3 or 4]), math.random(#t.tips), 0, 0
    local function speak()
        local total = 0
        for _, l in ipairs(said) do total = total + vim.fn.strchars(l) end
        if shown < total then shown = shown + 1 else
            wait = wait + 1
            if wait > 170 then which = which % #t.tips + 1 said, shown, wait = wrap(t.tips[which]), 0, 0 elseif wait > 1 then return end
        end
        vim.api.nvim_buf_clear_namespace(buf, ns_talk, 0, -1)
        local left = shown
        for i, l in ipairs(said) do
            if left <= 0 or i > 3 then break end
            vim.api.nvim_buf_set_extmark(buf, ns_talk, talk + i - 1, 0, { virt_text = { { vim.fn.strcharpart(l, 0, left), "Vim95Bright" }, { left < vim.fn.strchars(l) and "▌" or "", "Vim95Bright" } }, virt_text_win_col = col + 2 })
            left = left - vim.fn.strchars(l)
        end
    end

    draw()
    spin()
    every("talk", 70 * laptop, speak)

    local function map(k, f) vim.keymap.set("n", k, f, { buffer = buf, nowait = true, silent = true }) end
    local function here() local y = vim.fn.line(".") for i, it in ipairs(items) do if it.row == y then return i end end return 1 end
    local function go(i) i = (i - 1) % #items + 1 vim.api.nvim_win_set_cursor(win, { items[i].row, col + 4 }) end
    for _, k in ipairs({ "j", "<Down>", "<Tab>" }) do map(k, function() go(here() + 1) end) end
    for _, k in ipairs({ "k", "<Up>", "<S-Tab>" }) do map(k, function() go(here() - 1) end) end
    for _, k in ipairs({ "h", "l", "<Left>", "<Right>" }) do map(k, "<Nop>") end
    map("<CR>", function() items[here()].run() end)
    map("<LeftRelease>", function() local m = vim.fn.getmousepos() for _, it in ipairs(items) do if m.winid == win and it.row == m.line and m.wincol > col then return it.run() end end end)
    for _, k in ipairs({ "f", "r", "g", "n", "c", "q", "1", "2", "3" }) do map(k, function() for _, it in ipairs(items) do if it.key == k then return it.run() end end end) end
    map("i", function() A.new() vim.cmd.startinsert() end)

    local group = vim.api.nvim_create_augroup("Vim95Start" .. buf, { clear = true })
    vim.api.nvim_create_autocmd({ "VimResized", "WinResized", "ColorScheme" }, { group = group, callback = function() vim.schedule(function() if alive() then draw() spin() shown = math.max(0, shown - 1) wait = 0 end end) end })
    vim.api.nvim_create_autocmd("BufWinLeave", { group = group, buffer = buf, once = true, callback = function()
        for k in pairs(timers) do stop(k) end
        pcall(vim.api.nvim_del_augroup_by_id, group)
        vim.schedule(function() if vim.api.nvim_win_is_valid(win) then for k, v in pairs(saved) do pcall(vim.api.nvim_set_option_value, k, v, { win = win, scope = "local" }) end end end)
    end })
end

return M
