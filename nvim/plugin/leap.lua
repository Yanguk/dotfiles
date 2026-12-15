-- leap 은 스스로 지연 로드하므로 바로 매핑만 건다

vim.pack.add({ "https://codeberg.org/andyg/leap.nvim" })

vim.keymap.set({ "n", "x", "o" }, "s", "<Plug>(leap)", { desc = "Leap" })
vim.keymap.set("n", "S", "<Plug>(leap-from-window)", { desc = "Leap from Window" })
-- 원격 동작: 다른 위치로 가서 operator 를 수행하고 돌아온다 (flash remote 대체)
vim.keymap.set("o", "r", "<Plug>(leap-visit)", { desc = "Leap Visit" })
vim.keymap.set({ "x", "o" }, "R", function()
  require("leap.treesitter").select({
    opts = require("leap.user").with_traversal_keys("R", "r"),
  })
end, { desc = "Leap Treesitter Select" })
