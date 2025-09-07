return {
  'numToStr/Comment.nvim',
  opts = {
    padding = true
    -- add any options here
  },
  config = function()
    require('Comment').setup()
  end
}
