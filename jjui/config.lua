function setup(config)
  config.action("workspace-picker", function()

    local output, err = jj("workspace", "list")

    if err then
      flash({ text = tostring(err), error = true })
      return
    end

    local options = {}

    for _, line in ipairs(split_lines(output)) do
      local name = line:match("^%s*(.-):%s+.+$")

      if name then
        table.insert(options, name)
      end
    end

    local selected = choose({
      options = options,
      title = "Switch Workspace",
    })

    if not selected then
      return
    end

    -- 기본 출력에는 경로가 없으므로 템플릿으로 이름 → 경로를 따로 조회한다
    local name = selected:gsub(" %(current%)$", "")
    local roots_output, roots_err = jj("workspace", "list", "-T", 'name ++ "\\t" ++ root ++ "\\n"')

    if roots_err then
      flash({ text = tostring(roots_err), error = true })
      return
    end

    local path = ""

    for _, line in ipairs(split_lines(roots_output)) do
      local n, root = line:match("^([^\t]*)\t?(.*)$")

      if n == name then
        path = root
      end
    end

    -- 구버전 jj로 만든 원본 워크스페이스는 경로가 기록되어 있지 않으므로 `jj git root`에서 역산한다
    if path == "" then
      local git_root = (jj("git", "root") or ""):match("^%s*(.-)%s*$")
      path = git_root:match("^(.*)/%.git$") or git_root:match("^(.*)/%.jj/repo/store/git$") or ""
    end

    if path == "" then
      flash({ text = "Workspace has no recorded path: " .. name, error = true })
      return
    end

    -- 다른 워크스페이스에서 작업하면 대상 워크스페이스가 stale 상태가 되므로 전환 전에 갱신한다
    -- (stale이 아니면 아무것도 하지 않음)
    local _, stale_err = jj("-R", path, "workspace", "update-stale")

    if stale_err then
      flash({ text = tostring(stale_err), error = true })
      return
    end

    local ok, switch_err = change_workspace(path)

    if not ok then
      flash({
        text = tostring(switch_err),
        error = true,
      })
      return
    end

    revisions.refresh()

    flash("Workspace switched: " .. selected)

  end, {
    key = "W",
    scope = "revisions",
    desc = "Switch Workspace",
  })
end
