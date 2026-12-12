return {
  "crates.nvim",
  src = "https://github.com/saecki/crates.nvim",
  event = { event = "BufRead", pattern = "Cargo.toml" },
  after = function()
    require("crates").setup()
  end,
}
