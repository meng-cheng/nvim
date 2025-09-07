return {
  "jpalardy/vim-slime",
  -- load only when you hit the keys below (or run :Slime*)
  keys = {
    { "gz",  "<Plug>SlimeMotionSend", mode = { "n", "x" }, desc = "Slime send (motion/selection)", remap = true },
    { "gzz", "<Plug>SlimeLineSend",   mode = "n",           desc = "Slime send current line",      remap = true },
    { "gzc", "<Plug>SlimeConfig",     mode = "n",           desc = "Slime select target",          remap = true },
  },

  init = function()
    -- must be set *before* the plugin loads
    vim.g.slime_target = "neovim"          -- send to a Neovim terminal
    vim.g.slime_no_mappings = 1            -- we provide our own maps

    -- nice-to-haves
    vim.g.slime_input_pid = 0
    vim.g.slime_suggest_default = 1
    vim.g.slime_menu_config = false
    vim.g.slime_neovim_ignore_unlisted = 1

    -- OPTIONAL QUALITY-OF-LIFE:
    -- Auto-pick a terminal in the current tab if possible,
    -- so you rarely need :SlimeConfig.
    vim.g.slime_get_jobid = function()
      -- Prefer the last-focused terminal in the current tabpage.
      local wins = vim.api.nvim_tabpage_list_wins(0)
      for _, w in ipairs(wins) do
        local buf = vim.api.nvim_win_get_buf(w)
        if vim.bo[buf].buftype == "terminal" then
          local ok, jid = pcall(vim.api.nvim_buf_get_var, buf, "terminal_job_id")
          if ok and type(jid) == "number" then
            return jid
          end
        end
      end
      -- Fall back to “ask me” behavior by returning nil
      return nil
    end
  end,

  config = function()
    -- You can put per-target tuning here if you like.
    -- (Nothing required; globals are already set in `init`.)
  end,
}

