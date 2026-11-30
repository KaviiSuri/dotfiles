-- Plain keymap with `desc`; which-key picks it up when it loads (no need to require it at startup).
vim.keymap.set('n', '<leader>tt', '<cmd>TransparentToggle<CR>', { desc = '[T]oggle [T]ransparency' })
