return {
  "tree-sitter-ghostty",
  src = "https://github.com/bezhermoso/tree-sitter-ghostty",
  build = function(path)
    vim.system({ "make", "nvim_install" }, { cwd = path })
  end,
  ft = "ghostty",
}
