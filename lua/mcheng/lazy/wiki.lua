return {
  "lervag/wiki.vim",
  config = function()
    vim.g.wiki_root = "~/wiki"    -- your wiki directory
    vim.g.wiki_filetypes = { "md" }
  end,
}
