-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Stop pylsp early (before VeryLazy) so persistence.nvim session restore doesn't sneak it in
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client.name == "pylsp" then
      vim.lsp.stop_client(client.id)
    end
  end,
})

vim.opt.guicursor = {
  "n-v-c:block", -- Normal, Visual, Command: block cursor
  "i-ci-ve:ver35-iCursor", -- Insert, Command Insert, Visual Ex: thicker vertical bar, bright color
  "r-cr:hor20", -- Replace modes: horizontal underline cursor
  "o:hor50", -- Operator-pending: half-height underline
  "a:blinkwait700-blinkon400-blinkoff250", -- blinking behavior
  "sm:block-blinkwait175-blinkon150-blinkoff150",
}

-- Bright insert-mode cursor (re-applied after every colorscheme load so themes can't reset it)
local function set_cursor_hl()
  vim.api.nvim_set_hl(0, "iCursor", { fg = "#1a1b26", bg = "#ff9e64" })
end
set_cursor_hl()
vim.api.nvim_create_autocmd("ColorScheme", { callback = set_cursor_hl })

-- Ukrainian layout: use normal-mode hotkeys without switching to English
local function escape(str)
  return vim.fn.escape(str, [[;,"|\]])
end
local en = [[`qwertyuiop[]asdfghjkl;'zxcvbnm,.]]
local uk = [[ʼйцукенгшщзхїфівапролджєячсмитьбю]]
local en_shift = [[~QWERTYUIOP{}ASDFGHJKL:"ZXCVBNM<>]]
local uk_shift = [[₴ЙЦУКЕНГШЩЗХЇФІВАПРОЛДЖЄЯЧСМИТЬБЮ]]
vim.opt.langmap = vim.fn.join({
  escape(uk_shift) .. ";" .. escape(en_shift),
  escape(uk) .. ";" .. escape(en),
}, ",")

-- PlatformIO CLI (`pio`) lives outside the shell PATH
vim.env.PATH = vim.env.PATH .. ":" .. vim.fn.expand("~/.platformio/penv/bin")
