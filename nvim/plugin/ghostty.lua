local function build(path)
  -- make 가 없으면 vim.system 이 에러를 던진다
  local ok, err = pcall(vim.system, { "make", "nvim_install" }, { cwd = path })

  if not ok then
    vim.notify("tree-sitter-ghostty build 실패\n" .. err, vim.log.levels.ERROR)
  end
end

vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    if ev.data.spec.name == "tree-sitter-ghostty" and ev.data.kind == "update" then
      build(ev.data.path)
    end
  end,
})

vim.pack.add({ "https://github.com/bezhermoso/tree-sitter-ghostty" }, {
  load = function(plug)
    vim.cmd.packadd(plug.spec.name)

    -- 첫 설치 (fff.lua 참고)
    if not vim.uv.fs_stat(plug.path .. "/parser/ghostty.so") then
      build(plug.path)
    end
  end,
})
