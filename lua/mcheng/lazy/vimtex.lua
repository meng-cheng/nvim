return {
    "lervag/vimtex",
    -- tag = "v2.15",
    init = function()
      -- vim.g.vimtex_view_method = "general"
      vim.g.vimtex_view_method = "skim"
      vim.g.vimtex_view_skim_activate = 1
      vim.g.vimtex_imaps_enabled = 0
      vim.g.vimtex_quickfix_mode = 0
      vim.g.vimtex_quickfix_open_on_warning = 0  
      vim.g.vimtex_complete_enabled = 1
    end
}
