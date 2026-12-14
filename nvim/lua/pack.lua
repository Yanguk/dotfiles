-- 플러그인 로더: lua/plugins/*.lua 의 lz.n 스펙을 모아 vim.pack 으로 설치하고 lz.n 으로 로드한다.
-- 스펙: [1] = 이름(디렉터리 이름), src = 저장소 URL, version?, build?(path)
-- src, version, build 는 lz.n 이 무시하는 추가 필드

local specs = {}

for file in vim.fs.dir(vim.fn.stdpath("config") .. "/lua/plugins") do
  local mod = require("plugins." .. file:gsub("%.lua$", ""))
  vim.list_extend(specs, type(mod[1]) == "table" and mod or { mod })
end

local pack_specs, builds = {}, {}

for _, spec in ipairs(specs) do
  table.insert(pack_specs, { name = spec[1], src = spec.src, version = spec.version })
  builds[spec[1]] = spec.build
end

-- 설치·업데이트 직후 build 실행. 첫 설치(lockfile 포함)도 잡으려면 vim.pack.add 전에 등록
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local build = builds[ev.data.spec.name]

    if build and (ev.data.kind == "install" or ev.data.kind == "update") then
      -- build 가 플러그인 코드를 쓰므로 rtp 에 없으면 올린다 (두 번 packadd 하면 plugin/ 이 다시 실행됨)
      if not vim.list_contains(vim.api.nvim_list_runtime_paths(), ev.data.path) then
        vim.cmd.packadd(ev.data.spec.name)
      end

      -- vim.pack 은 PackChanged 를 pcall 없이 실행하므로 여기서 에러가 나면
      -- 나머지 플러그인 build 와 lockfile 기록까지 중단된다. 실패는 알리기만 하고 넘어간다
      local ok, err = pcall(build, ev.data.path)

      if not ok then
        vim.notify(("build 실패: %s\n%s"):format(ev.data.spec.name, err), vim.log.levels.ERROR)
      end
    end
  end,
})

vim.pack.add({ "https://github.com/lumen-oss/lz.n" }) -- lz.n 은 바로 로드
vim.pack.add(pack_specs, { load = function() end }) -- 나머지는 설치만 하고

-- lz.n 기본값은 packadd. init.lua 안에서 packadd 하면 plugin/ 이 바로 실행되고
-- 시작 과정(load-plugins)에서 한 번 더 실행되므로, 그 전(v:vim_did_init == 0)엔 packadd! 를 쓴다 (:h :packadd)
vim.g.lz_n = {
  load = function(name)
    vim.cmd.packadd({ name, bang = vim.v.vim_did_init == 0 })
  end,
}

require("lz.n").load(specs) -- 로드는 lz.n 이 트리거에 맞춰서
