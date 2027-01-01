-- What the menus, the function keys and the start screen do. Uses the picker you have, or plain Neovim.
local M = {}
local function feed(keys, mode) vim.api.nvim_feedkeys(vim.keycode(keys), mode or "n", false) end
local function run(cmd) return function()
    local ok, e = pcall(vim.cmd, cmd)
    if not ok then vim.notify((tostring(e):gsub("^.-(E%d+)", "%1")), vim.log.levels.WARN) end
end end

local PICK = { -- fzf-lua, telescope, snacks, mini.pick, and the fallback
    files = { "files", "find_files", "files", "files", function() feed(":edit ") end },
    recent = { "oldfiles", "oldfiles", "recent", nil, run("browse oldfiles") },
    grep = { "live_grep", "live_grep", "grep", "grep_live", function() feed(":vimgrep // **<Left><Left><Left><Left>") end },
    buffers = { "buffers", "buffers", "buffers", "buffers", function() vim.cmd("ls") feed(":buffer ") end },
    help = { "helptags", "help_tags", "help", "help", function() feed(":help ") end },
}
local function pick(kind) return function()
    local p, ok, m = PICK[kind], nil, nil
    ok, m = pcall(require, "fzf-lua")
    if ok and vim.fn.executable("fzf") == 1 then return m[p[1]]() end
    ok, m = pcall(require, "telescope.builtin")
    if ok then return m[p[2]]() end
    if _G.Snacks and Snacks.config and Snacks.config.picker and Snacks.config.picker.enabled then return Snacks.picker[p[3]]() end
    if _G.MiniPick and p[4] then return MiniPick.builtin[p[4]]() end
    p[5]()
end end

M.new, M.save, M.exit, M.undo, M.redo, M.spell = run("enew"), run("write"), run("confirm quit"), run("undo"), run("redo"), run("setlocal spell!")
M.files, M.recent, M.grep, M.buffers, M.help = pick("files"), pick("recent"), pick("grep"), pick("buffers"), pick("help")
M.find, M.replace = function() feed("/") end, function() feed(":%s/") end
M.comment = function() feed(vim.fn.mode() == "n" and "gcc" or "gc", "m") end
M.keys = function() run(vim.fn.exists(":WhichKey") == 2 and "WhichKey" or "map")() end
M.window = run("wincmd w")
M.config = function() vim.cmd.edit(vim.fn.fnameescape(vim.env.MYVIMRC or vim.fn.stdpath("config") .. "/init.lua")) end
function M.has_tex() return #vim.api.nvim_get_runtime_file("autoload/vimtex.vim", false) > 0 end
local function tex() return vim.bo.filetype == "tex" and vim.fn.exists(":VimtexCompile") == 2 end
M.build = function() run(tex() and "VimtexCompile" or "make")() end
M.pdf, M.toc, M.errors = run("VimtexView"), run("VimtexTocToggle"), run("VimtexErrors")
M.night, M.edit = function() require("vim95").style("night") end, function() require("vim95").style("edit") end
M.start = function() vim.cmd.enew() require("vim95.start").open() end
return M
