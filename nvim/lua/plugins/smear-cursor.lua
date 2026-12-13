return {
  "smear-cursor.nvim",
  src = "https://github.com/sphamba/smear-cursor.nvim",
  event = "DeferredUIEnter",
  after = function()
    require("smear_cursor").setup({ -- Default  Range
      -- faster config
      stiffness = 0.8, -- 0.6      [0, 1]
      trailing_stiffness = 0.5, -- 0.4      [0, 1]
      stiffness_insert_mode = 0.7, -- 0.5      [0, 1]
      trailing_stiffness_insert_mode = 0.7, -- 0.5      [0, 1]
      damping = 0.8, -- 0.65     [0, 1]
      damping_insert_mode = 0.8, -- 0.7      [0, 1]
      distance_stop_animating = 0.5, -- 0.1      > 0
      -- tiny-cmdline 플로팅 cmdline 과 좌표가 안 맞아 cmdline 진입 시 smear 끔
      smear_to_cmd = false,
    })
  end,
}
