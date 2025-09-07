return {
  "neovim/nvim-lspconfig",
  dependencies = {
    "williamboman/mason.nvim",
    "williamboman/mason-lspconfig.nvim",
    "hrsh7th/cmp-nvim-lsp",
    "hrsh7th/cmp-buffer",
    "hrsh7th/cmp-path",
    "hrsh7th/cmp-cmdline",
    "hrsh7th/nvim-cmp",
    "micangl/cmp-vimtex",
    "L3MON4D3/LuaSnip",
    "saadparwaiz1/cmp_luasnip",
    "j-hui/fidget.nvim",
  },
  config = function()

    -- drop this at the very top of your lsp.lua's config() body
    do
      local orig = vim.notify
      vim.notify = function(msg, level, opts)
        if type(msg) == "string" and msg:match("^Client .- quit with exit code 1") then
          return  -- swallow the noisy toast
        end
        return orig(msg, level, opts)
      end
    end

    local lspconfig = require("lspconfig")
    local util = lspconfig.util

    -- capabilities for nvim-cmp
    local capabilities = require("cmp_nvim_lsp").default_capabilities(
      vim.lsp.protocol.make_client_capabilities()
    )

    require("fidget").setup({})
    require("mason").setup()

    -- Do NOT include "julials" here; mason doesn't manage it anyway.
    require("mason-lspconfig").setup({
      ensure_installed = { "ruff", "pyright" },
      handlers = {
        -- default handler (skip julials)
        function(server_name)
          if server_name ~= "julials" then
            lspconfig[server_name].setup({ capabilities = capabilities })
          end
        end,

        -- Ruff
        ["ruff"] = function()
          lspconfig.ruff.setup({
            capabilities = capabilities,
            root_dir = util.root_pattern("pyproject.toml", "ruff.toml", ".git") or vim.fn.getcwd(),
            init_options = { settings = { args = {} } },
          })
        end,

        -- Pyright
        ["pyright"] = function()
          lspconfig.pyright.setup({
            capabilities = capabilities,
            root_dir = util.root_pattern("pyproject.toml", ".git") or vim.fn.getcwd(),
            settings = {
              python = {
                analysis = {
                  typeCheckingMode = "basic",
                  autoImportCompletions = true,
                  useLibraryCodeForTypes = true,
                },
              },
            },
          })
        end,
      },
    })

    -- ---- Julia LS: set up OUTSIDE mason handlers ----
    local lsenvironment = vim.fn.stdpath("data") .. "/julia_ls_env" -- ~/.local/share/nvim/julia_ls_env
    vim.fn.mkdir(lsenvironment, "p")

    local script = vim.fs.joinpath(vim.fn.stdpath("config"), "helpers", "julia_languageserver.jl") -- ~/.config/nvim/helpers/julia_languageserver.jl

    if vim.g.__julials_setup_done then return end
    vim.g.__julials_setup_done = true

    lspconfig.julials.setup({
      name = "julials",
      capabilities = capabilities,
      filetypes = { "julia" },
      single_file_support = true,

      root_dir = util.root_pattern("Project.toml", "Manifest.toml", ".git"),

      on_new_config = function(new_config, root_dir)
        -- Look upward from the root_dir for a Project.toml
        local project = vim.fs.find("Project.toml", { upward = true, path = root_dir })[1]
        local env
        if project then
          env = vim.fs.dirname(project)
        else
          -- fallback to your default global environment (adjust version if needed)
          env = vim.fn.expand("~/.julia/environments/v1.11")
        end

        new_config.cmd = {
          "julia",
          "--project=" .. env,
          "--startup-file=no",
          "--history-file=no",
          script,
        }
        new_config.cmd_env = {
          JULIA_PKG_PRECOMPILE_AUTO = "0",  -- <- avoid precomp during LS startup
          -- JULIA_NUM_THREADS = "1",          -- <- keep LS lightweight/stable
        }
      end,

      on_attach = function(_, bufnr)
        vim.bo[bufnr].formatexpr = ''
        local opts = { buffer = bufnr, desc = "Show hover documentation" }
        vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
      end,
    })

    -- configure snippets for latex

    local cmp = require("cmp")
    local luasnip = require("luasnip")

    cmp.setup({
      snippet = {
        expand = function(args)
          luasnip.lsp_expand(args.body)  -- enable snippet expansion
        end,
      },
      sources = {
        { name = "path" },
        { name = "nvim_lsp" },
        { name = "luasnip" },                 -- <-- add LuaSnip source
        { name = "buffer", keyword_length = 3 },
      },
      mapping = cmp.mapping.preset.insert({
        ["<CR>"] = cmp.mapping.confirm({ select = true }),

        ["<Tab>"] = cmp.mapping(function(fallback)
          if cmp.visible() then
            cmp.select_next_item()
          elseif luasnip.expand_or_locally_jumpable() then
            luasnip.expand_or_jump()
          else
            fallback()
          end
        end, { "i", "s" }),

        ["<S-Tab>"] = cmp.mapping(function(fallback)
          if cmp.visible() then
            cmp.select_prev_item()
          elseif luasnip.jumpable(-1) then
            luasnip.jump(-1)
          else
            fallback()
          end
        end, { "i", "s" }),
      }),
    })

    cmp.setup.filetype("tex", {
      sources = cmp.config.sources({
        { name = "vimtex" },     -- labels (\label), refs, cites (via vimtex)
        { name = "luasnip" },
        { name = "buffer" },
        { name = "path" },
      }),
    })
    -- nvim-cmp
    cmp.setup.cmdline({ "/", "?" }, {
      mapping = cmp.mapping.preset.cmdline(),
      sources = { { name = "buffer" } },
    })
    cmp.setup.cmdline(":", {
      mapping = cmp.mapping.preset.cmdline(),
      sources = cmp.config.sources({ { name = "path" } }, { { name = "cmdline" } }),
    })
  end,
}
