vim.pack.add({ "https://github.com/windwp/nvim-ts-autotag" }, { load = function() end })

local group = vim.api.nvim_create_augroup("user_ts_autotag_load", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "typescript", "javascript", "javascriptreact", "typescriptreact", "html", "markdown" },
  callback = function(args)
    vim.api.nvim_clear_autocmds({ group = group }) -- 한 번만 로드 (once 는 패턴마다 따로 적용됨)
    vim.cmd.packadd("nvim-ts-autotag")
    require("nvim-ts-autotag").setup({})

    -- 지금 처리 중인 FileType 은 방금 등록된 autocmd 에 전달되지 않으므로 첫 버퍼에 다시 실행
    vim.api.nvim_exec_autocmds("FileType", { group = "nvim_ts_xmltag", buf = args.buf, modeline = false })
  end,
})
