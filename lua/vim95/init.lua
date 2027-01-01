-- vim95.nvim: Neovim as MS-DOS EDIT on a Japanese Windows 95.
local M = {}

M.options = {
    style = "night",  -- "night" or "edit"
    lang = "en",      -- "en" or "es"
    start = true,     -- start screen when Neovim opens without files
    menu = true,      -- menu bar on top, replaces the tabline
    status = true,    -- mode and function keys at the bottom, replaces the statusline
    titles = true,    -- file name on top of every window, replaces the winbar
    keys = true,      -- F1 to F10 and Alt+letter, only the ones you have not mapped
    images = true,    -- real images in kitty. false always draws with characters
    turns = 3,        -- turns of the flag before it stops, 0 to keep it still
}

function M.text() return require("vim95.text")[M.options.lang] or require("vim95.text").en end

function M.style(name)
    M.options.style = name
    vim.cmd.colorscheme(name == "edit" and "vim95-edit" or "vim95")
end

function M.setup(opts)
    M.options = vim.tbl_extend("force", M.options, opts or {})
    M.style(M.options.style)
    local bars, group = require("vim95.bars"), vim.api.nvim_create_augroup("Vim95", { clear = true })
    bars.enable(M.options)
    -- Another colorscheme takes the bars away, and coming back restores them.
    vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = function(a)
        if a.match:find("^vim95") then bars.enable(M.options) else bars.disable() end
    end })
    vim.api.nvim_create_user_command("Vim95", function(a)
        if a.args == "start" then require("vim95.start").open() elseif a.args == "night" or a.args == "edit" then M.style(a.args) else vim.notify("Vim95: start, night, edit") end
    end, { nargs = "?", force = true, complete = function() return { "start", "night", "edit" } end })
    if M.options.start then
        local function first()
            local b = vim.api.nvim_get_current_buf()
            if vim.fn.argc() == 0 and vim.api.nvim_buf_get_name(b) == "" and vim.bo[b].buftype == "" and not vim.bo[b].modified and vim.api.nvim_buf_line_count(b) == 1 and vim.fn.getline(1) == "" then require("vim95.start").open() end
        end
        if vim.v.vim_did_enter == 1 then first() else vim.api.nvim_create_autocmd("VimEnter", { group = group, once = true, nested = true, callback = first }) end
    end
end

return M
