vim.pack.add({ "https://github.com/dmmulroy/ts-error-translator.nvim" }, { load = function() end })

local group = vim.api.nvim_create_augroup("user_ts_error_translator_load", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "typescript", "typescriptreact" },
  callback = function()
    vim.api.nvim_clear_autocmds({ group = group }) -- 한 번만 로드 (once 는 패턴마다 따로 적용됨)
    vim.cmd.packadd("ts-error-translator.nvim")
    require("ts-error-translator").setup({})
  end,
})
