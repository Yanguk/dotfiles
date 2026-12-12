local command = vim.api.nvim_create_user_command

-- 가장 가까운 package.json 옆에 biome 설정이 있으면 biome, 없으면 prettier
local function jsTsFormatter(bufnr)
  local root = vim.fs.root(bufnr, "package.json")

  if root and (vim.uv.fs_stat(root .. "/biome.json") or vim.uv.fs_stat(root .. "/biome.jsonc")) then
    return { "biome-check" }
  end

  return { "prettier" }
end

return {
  "conform.nvim",
  src = "https://github.com/stevearc/conform.nvim",
  event = "BufWritePre",
  cmd = { "ConformInfo", "Format", "FormatDisable", "FormatEnable", "FormatToggle" },
  keys = {
    { "<leader>fm", "<cmd>Format<cr>", desc = "Format buffer" },
    { "<leader>fm", ":Format<cr>", desc = "Format selection", mode = { "x" } },
    { "<leader>tf", "<cmd>FormatToggle<cr>", desc = "Toggle autoformat" },
  },
  after = function()
    command("FormatDisable", function(args)
      if args.bang then
        -- FormatDisable! will disable formatting just for this buffer
        vim.b.disable_autoformat = true
      else
        vim.g.disable_autoformat = true
      end
    end, {
      desc = "Disable autoformat-on-save",
      bang = true,
    })

    command("FormatEnable", function()
      vim.b.disable_autoformat = false
      vim.g.disable_autoformat = false
    end, {
      desc = "Enable autoformat-on-save",
    })

    command("FormatToggle", function()
      if vim.g.disable_autoformat then
        vim.g.disable_autoformat = false
        vim.b.disable_autoformat = false
        vim.notify("Autoformat Enabled")
      else
        vim.g.disable_autoformat = true
        vim.b.disable_autoformat = true
        vim.notify("Autoformat Disabled")
      end
    end, {
      desc = "Toggle autoformat-on-save",
    })

    command("Format", function(args)
      local range = nil

      if args.count ~= -1 then
        local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
        range = {
          start = { args.line1, 0 },
          ["end"] = { args.line2, end_line:len() },
        }
      end

      require("conform").format({ async = true, lsp_format = "fallback", range = range })
    end, { range = true })

    require("conform").setup({
      formatters = {
        kulala = {
          command = "kulala-fmt",
          args = { "format", "$FILENAME" },
          stdin = false,
        },
      },
      formatters_by_ft = {
        http = { "kulala" },
        lua = { "stylua" },
        javascript = jsTsFormatter,
        typescript = jsTsFormatter,
        javascriptreact = jsTsFormatter,
        typescriptreact = jsTsFormatter,
        markdown = { "prettier" },
        html = { "prettier" },
        json = { "prettier" },
        jsonc = { "prettier" },
        css = { "prettier" },
        kdl = { "kdlfmt" },

        -- racket = { "raco" },
        sh = { "shfmt" },
        zsh = { "beautysh" },
        -- rust = { "rustfmt" }, @deprecated
        -- c = { "clang_format" },

        toml = { "taplo" },
        yaml = { "yamlfmt" },
        zig = { "zigfmt" },
        nix = { "nixfmt" },
        terraform = { "terraform_fmt" },
        kotlin = { "ktfmt" },
      },
      format_on_save = function(bufnr)
        -- Disable with a global or buffer-local variable
        if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
          return
        end

        return { timeout_ms = 1000, lsp_format = "fallback" }
      end,
    })

    vim.cmd("FormatDisable")
  end,
}
