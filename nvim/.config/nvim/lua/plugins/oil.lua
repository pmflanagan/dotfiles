return {
  'stevearc/oil.nvim',
  lazy = false,
  opts = { columns = {} },
  keys = {
    { '-', '<cmd>Oil<cr>', desc = 'Open parent directory' },
    {
      '<leader>e',
      function()
        local pane = vim.t.oil_sidebar
        if pane and vim.api.nvim_win_is_valid(pane) and vim.bo[vim.api.nvim_win_get_buf(pane)].filetype == 'oil' then
          if #vim.api.nvim_tabpage_list_wins(0) > 1 then
            vim.api.nvim_win_close(pane, false)
          end
          return
        end
        vim.cmd('topleft vertical 30split')
        vim.t.oil_sidebar = vim.api.nvim_get_current_win()
        vim.wo.winfixwidth = true
        vim.cmd.Oil()
      end,
      desc = 'Toggle Oil sidebar',
    },
  },
}
