vim.pack.add({ "https://github.com/MeanderingProgrammer/render-markdown.nvim" }, { load = function() end })

vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  once = true,
  callback = function()
    -- plugin/ 이 packadd 시점에 g:render_markdown_config 로 setup 하고 현재 버퍼에 바로 attach 하므로,
    -- 그 뒤에 setup 하면 첫 버퍼는 기본 설정으로 붙는다. 설정은 여기서 넘긴다
    vim.g.render_markdown_config = {
      completions = { blink = { enabled = true } },
      anti_conceal = {
        enabled = false,
      },
    }

    -- blink 소스 등록은 첫 attach 때 한 번만 시도하므로 blink 를 먼저 로드
    vim.api.nvim_exec_autocmds("InsertEnter", { group = "user_blink_load" })

    vim.cmd.packadd("render-markdown.nvim")
  end,
})
