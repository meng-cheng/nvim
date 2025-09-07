return {
  "iamcco/markdown-preview.nvim",
  ft = { "markdown" },                  -- lazy-load on markdown
  build = "cd app && npm install",      -- or: "cd app && npm ci"
  config = function()
    vim.g.mkdp_auto_start = 0
    vim.g.mkdp_auto_close = 0
    vim.g.mkdp_refresh_slow = 0
    -- optional:
    -- vim.g.mkdp_browser = "firefox"
  end,
}
