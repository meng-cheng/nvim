-- Compiler command templates
local pdflatex = "pdflatex -file-line-error -interaction=nonstopmode "
  .. "-halt-on-error -synctex=1 -output-directory=%:h %"
local latexmk = "latexmk -pdf -output-directory=%:h %"

-- Buffer-local flag: 0 = pdflatex, 1 = latexmk
vim.b.tex_use_latexmk = vim.b.tex_use_latexmk or 0

-- Helper: set makeprg depending on toggle
local function set_makeprg()
  if vim.b.tex_use_latexmk == 1 then
    vim.opt_local.makeprg = vim.fn.expand(latexmk)
  else
    vim.opt_local.makeprg = vim.fn.expand(pdflatex)
  end
end

-- Toggle function
local function toggle_latexmk()
  if vim.b.tex_use_latexmk == 1 then
    vim.b.tex_use_latexmk = 0
  else
    vim.b.tex_use_latexmk = 1
  end
  set_makeprg()
  print("makeprg set to " .. (vim.b.tex_use_latexmk == 1 and "latexmk" or "pdflatex"))
end

-- Expose toggle command
vim.api.nvim_buf_create_user_command(0, "TexToggleLatexmk", toggle_latexmk, {})

-- Optional keymap (buffer-local)
vim.keymap.set("n", "<leader>tl", toggle_latexmk, { buffer = true, desc = "Toggle latexmk/pdflatex" })

-- Initialize makeprg for this buffer
set_makeprg()

-- =======================================================

-- Regain focus to iTerm after inverse search from Skim

-- Change this to your terminal app name if you like:
-- Common options: "iTerm", "Terminal", "Alacritty", "kitty"
local TERMINAL_APP = "iTerm"

local function TexFocusVim()
  -- launch (or focus) the terminal app without blocking nvim
  vim.fn.jobstart({ "open", "-a", TERMINAL_APP }, { detach = true })
  vim.cmd("redraw!")
end

-- Autocmd group for vimtex reverse search
vim.api.nvim_create_augroup("vimtex_event_focus", { clear = true })
vim.api.nvim_create_autocmd("User", {
  group = "vimtex_event_focus",
  pattern = "VimtexEventViewReverse",
  callback = TexFocusVim,
})
