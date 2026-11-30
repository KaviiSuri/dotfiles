-- You can add your own plugins here or in other files in this directory!
--  I promise not to create any merge conflicts in this directory :)
--
-- See the kickstart.nvim README for more information
return {
  -- {
  --   dir = '~/code/KaviiSuri/stackmap.nvim',
  -- },
  {
    'davidmh/mdx.nvim',
    event = { 'BufReadPre *.mdx', 'BufNewFile *.mdx' },
    dependencies = { 'nvim-treesitter/nvim-treesitter' },
  },
}
