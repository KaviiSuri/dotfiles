return {
  {
    -- Conjure!
    'Olical/conjure',
    ft = { 'clojure', 'fennel' },
    init = function()
      vim.g['conjure#mapping#doc_word'] = false
    end,
  },

  -- Structural editing, optional
  { 'guns/vim-sexp', ft = { 'clojure', 'fennel', 'scheme', 'lisp', 'janet', 'racket' } },
  {
    'tpope/vim-sexp-mappings-for-regular-people',
    ft = { 'clojure', 'fennel', 'scheme', 'lisp', 'janet', 'racket' },
    dependencies = { 'guns/vim-sexp' },
  },
  { 'tpope/vim-repeat', event = 'VeryLazy' },
  { 'tpope/vim-surround', event = 'VeryLazy' },
}
