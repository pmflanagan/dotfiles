return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false,
  build = ':TSUpdate',
  config = function()
    vim.api.nvim_create_autocmd('FileType', {
      callback = function(event)
        local lang = vim.treesitter.language.get_lang(event.match)
        if lang and vim.treesitter.language.add(lang) and vim.treesitter.query.get(lang, 'highlights') then
          vim.treesitter.start(event.buf, lang)
        end
      end,
    })
  end,
}
