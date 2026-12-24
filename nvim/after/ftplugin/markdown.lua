vim.b.minipairs_disable = true
vim.keymap.set("n", "<Leader>tm", "<Cmd>RenderMarkdown buf_toggle<CR>", { buf = 0, desc = "Markdown render" })
vim.keymap.set("n", "<Leader>mps", "<Cmd>MdKite start<CR>", { buf = 0, desc = "Markdown: Start preview" })
vim.keymap.set("n", "<Leader>mpS", "<Cmd>MdKite stop<CR>", { buf = 0, desc = "Markdown: Stop preview" })
vim.keymap.set("n", "<Leader>mpr", "<Cmd>MdKite refresh<CR>", { buf = 0, desc = "Markdown: Refresh preview" })
