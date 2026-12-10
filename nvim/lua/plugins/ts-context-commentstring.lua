-- 기본 주석(gc, gcc)에 treesitter 문맥별 commentstring 적용 (JSX/TSX 등)
-- https://github.com/JoosepAlviste/nvim-ts-context-commentstring/wiki/Integrations#native-commenting-in-neovim-010
return {
  "JoosepAlviste/nvim-ts-context-commentstring",
  event = "BufReadPost",
  opts = {
    enable_autocmd = false,
  },
  config = function(_, opts)
    require("ts_context_commentstring").setup(opts)

    local get_option = vim.filetype.get_option

    ---@diagnostic disable-next-line: duplicate-set-field
    vim.filetype.get_option = function(filetype, option)
      if option == "commentstring" then
        return require("ts_context_commentstring.internal").calculate_commentstring() or get_option(filetype, option)
      end

      return get_option(filetype, option)
    end
  end,
}
