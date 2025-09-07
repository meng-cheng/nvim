vim.keymap.set("n", "<leader>tj", function()
  vim.cmd("vsplit | terminal julia")
end, { desc = "Open Julia REPL in vsplit" })

-- Map <Esc> in terminal to go back to Normal mode
vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], { noremap = true }) 

vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, { desc = "Show diagnostics for line" })

vim.api.nvim_create_autocmd("FileType", {
  pattern = "tex",
  callback = function(event)
    vim.keymap.set("n", "<leader>tc", "<cmd>VimtexTocToggle<CR>", {
      buffer = event.buf,
      desc = "Toggle VimTeX TOC",
    })
  end,
})
-- <leader>tl and <leader>tj are used.



