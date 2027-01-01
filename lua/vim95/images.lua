-- The flag and the title as real images, using kitty's graphics protocol. They are placed with special
-- characters that Neovim handles like any other text, and kitty runs the animation by itself.
local M = {}
local PATH = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h:h") .. "/assets/"
local FLAG, TITLE, FRAMES, HOLE = 0x950001, 0x950002, 48, "\u{10EEEE}"
-- kitty's row and column marks (rowcolumn-diacritics)
local MARKS = {
    0x305, 0x30D, 0x30E, 0x310, 0x312, 0x33D, 0x33E, 0x33F, 0x346, 0x34A, 0x34B, 0x34C, 0x350, 0x351, 0x352, 0x357, 0x35B, 0x363, 0x364, 0x365, 0x366, 0x367,
    0x368, 0x369, 0x36A, 0x36B, 0x36C, 0x36D, 0x36E, 0x36F, 0x483, 0x484, 0x485, 0x486, 0x487, 0x592, 0x593, 0x594, 0x595, 0x597, 0x598, 0x599, 0x59C, 0x59D,
    0x59E, 0x59F, 0x5A0, 0x5A1, 0x5A8, 0x5A9, 0x5AB, 0x5AC, 0x5AF, 0x5C4, 0x610, 0x611, 0x612, 0x613, 0x614, 0x615, 0x616, 0x617, 0x657, 0x658,
}

function M.available()
    return vim.env.KITTY_WINDOW_ID ~= nil and not vim.env.TMUX and not vim.env.SSH_CONNECTION and vim.o.termguicolors and vim.api.nvim_ui_send ~= nil
end
local function send(control, file) vim.api.nvim_ui_send(("\27_G%s,q=2;%s\27\\"):format(control, file and vim.base64.encode(PATH .. file) or "")) end
local function forget() for _, id in ipairs({ FLAG, TITLE }) do send(("a=d,d=I,i=%d"):format(id)) end end

-- Rows of cells. The colour of the text is the number of the image.
local function cells(id, name, w, h)
    vim.api.nvim_set_hl(0, name, { fg = ("#%06x"):format(id) })
    local rows = {}
    for y = 1, h do
        local r = {}
        for x = 1, w do r[x] = HOLE .. vim.fn.nr2char(MARKS[y]) .. vim.fn.nr2char(MARKS[x]) end
        rows[y] = { { table.concat(r), name } }
    end
    return rows
end
function M.flag(w, h) return cells(FLAG, "Vim95ImageFlag", w, h) end
function M.title(w, h) return cells(TITLE, "Vim95ImageTitle", w, h) end

local loaded, size
function M.show(w, h, turns)
    if not loaded then
        loaded = true
        forget()
        send(("a=t,f=100,t=f,i=%d"):format(TITLE), "title.png")
        send(("a=t,f=100,t=f,i=%d"):format(FLAG), "flag/00.png")
        for i = 1, FRAMES - 1 do send(("a=f,f=100,t=f,i=%d,X=1,z=90"):format(FLAG), ("flag/%02d.png"):format(i)) end
        send(("a=a,i=%d,r=1,z=90"):format(FLAG))
        send(("a=p,U=1,i=%d,p=1,c=42,r=7"):format(TITLE))
        vim.api.nvim_create_autocmd("VimLeavePre", { callback = forget })
    end
    if not w then return end
    if size ~= w then
        size = w
        send(("a=d,d=i,i=%d"):format(FLAG))
        send(("a=p,U=1,i=%d,p=1,c=%d,r=%d"):format(FLAG, w, h))
    end
    send(("a=a,i=%d,c=1"):format(FLAG))
    if turns > 0 then send(("a=a,i=%d,s=3,v=%d"):format(FLAG, turns + 1)) end
end

return M
