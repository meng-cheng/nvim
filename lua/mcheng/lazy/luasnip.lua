return {
  {
    "L3MON4D3/LuaSnip",
    version = "v2.*",
    build = "make install_jsregexp",
    dependencies = { "rafamadriz/friendly-snippets" }, -- <-- important
    config = function()
      local ls = require("luasnip")

      -- friendly-snippets uses "latex" (and sometimes "plaintex") as filetypes.
      -- Map them onto Neovim's 'tex' filetype:
      ls.filetype_extend("tex", { "latex", "plaintex" })

      -- Load VSCode-format snippets from friendly-snippets
      require("luasnip.loaders.from_vscode").lazy_load()

      -- (keymaps, if you want)
      vim.keymap.set({ "i", "s" }, "<Tab>", function()
        if ls.expand_or_jumpable() then return "<Plug>luasnip-expand-or-jump" else return "<Tab>" end
      end, { expr = true, silent = true })
      vim.keymap.set({ "i", "s" }, "<S-Tab>", function()
        if ls.jumpable(-1) then return "<Plug>luasnip-jump-prev" else return "<S-Tab>" end
      end, { expr = true, silent = true })
    end,
  },
}

