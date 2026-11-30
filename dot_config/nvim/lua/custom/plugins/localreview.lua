return {
  {
    dir = "~/code/KaviiSuri/localreview.nvim",
    cond = function()
      return vim.uv.fs_stat(vim.fn.expand "~/code/KaviiSuri/localreview.nvim") ~= nil
    end,
    opts = {
      keys = {
        annotate = "<leader>ra",
        view = "<leader>rv",
        delete = "<leader>rd",
        next_review = "]r",
        prev_review = "[r",
        telescope = "<leader>rt",
        export = "<leader>re",
      },
      virtual_text = {
        enabled = true,
        hl_group = "Comment",
        stale_hl_group = "LocalReviewStale",
      },
      git = {
        track_commit = true,
      },
    },
  },
}
