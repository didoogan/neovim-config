-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Paste over selection without losing yanked content
vim.keymap.set("x", "p", '"_dP', { desc = "Paste without overwriting register" })
vim.keymap.set("t", "\033", "<C-\\><C-n>", { noremap = true, silent = true, desc = "Exit terminal mode" })

vim.keymap.set("n", "<leader>fy", function()
  vim.fn.setreg("+", vim.fn.expand("%"))
  vim.notify("Copied: " .. vim.fn.expand("%"))
end, { desc = "Copy Relative File Path" })

vim.keymap.set("n", "<leader>gw", "<cmd>DiffviewFileHistory %<cr>", {
  desc = "File History (Diffview)",
})
vim.keymap.set("n", "<leader>gW", "<cmd>DiffviewFileHistory<cr>", {
  desc = "Repository History (Diffview)",
})

vim.keymap.set("n", "]w", function()
  local wrap = not vim.wo.wrap
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_config(win).relative == "" then
      vim.wo[win].wrap = wrap
      vim.wo[win].linebreak = wrap
    end
  end
  vim.notify("wrap " .. (wrap and "on" or "off"))
end, { desc = "Toggle wrap/unwrap in all windows of tab" })
