require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

-- NvChad defaults that duplicate the <leader>s searches, <leader>e and the Alt terminals
for _, lhs in ipairs { "<leader>ff", "<leader>fw", "<leader>fz", "<leader>fh", "<leader>ma", "<C-n>", "<leader>h", "<leader>v", "<leader>pt" } do
  vim.keymap.del("n", lhs)
end

map("n", "<leader>e", "<cmd>NvimTreeToggle<cr>", { desc = "Toggle file explorer" })

-- search
map("n", "<leader>sg", "<cmd>Telescope live_grep<CR>", { desc = "Search by grep (cwd)" })
map("n", "<leader>sb", "<cmd>Telescope current_buffer_fuzzy_find<CR>", { desc = "Search buffer" })
map("n", "<leader>sf", "<cmd>Telescope find_files<CR>", { desc = "Search files" })
map("n", "<leader>sh", "<cmd>Telescope help_tags<CR>", { desc = "Search help" })
map("n", "<leader>sk", "<cmd>Telescope keymaps<CR>", { desc = "Search keymaps" })
map("n", "<leader>sm", "<cmd>Telescope marks<CR>", { desc = "Search marks" })
map("n", "<leader>sr", "<cmd>Telescope resume<CR>", { desc = "Search resume" })
map("n", "<leader>sw", "<cmd>Telescope grep_string<CR>", { desc = "Search word under cursor" })
map("n", "<leader>s\"", "<cmd>Telescope registers<CR>", { desc = "Search registers" })
map("n", "<leader>sd", "<cmd>Telescope diagnostics<CR>", { desc = "Search diagnostics" })
map("n", "<leader>ss", "<cmd>Telescope lsp_document_symbols<CR>", { desc = "Search document symbols" })
map("n", "<leader>sS", "<cmd>Telescope lsp_dynamic_workspace_symbols<CR>", { desc = "Search workspace symbols" })

-- git (diffview)
map("n", "<leader>gd", "<cmd>DiffviewOpen<cr>", { desc = "Git: diff all changes" })
map("n", "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", { desc = "Git: file history" })
map("n", "<leader>gH", "<cmd>DiffviewFileHistory<cr>", { desc = "Git: repo history" })
map("n", "<leader>gq", "<cmd>DiffviewClose<cr>", { desc = "Git: close diffview" })

-- competitive programming (CompetiTest / Codeforces)
map("n", "<leader>cr", "<cmd>CompetiTest run<CR>", { desc = "CP: Run tests" })
map("n", "<leader>cR", "<cmd>CompetiTest run_no_compile<CR>", { desc = "CP: Run (no compile)" })
map("n", "<leader>ca", "<cmd>CompetiTest add_testcase<CR>", { desc = "CP: Add testcase" })
map("n", "<leader>ce", "<cmd>CompetiTest edit_testcase<CR>", { desc = "CP: Edit testcase" })
map("n", "<leader>cd", "<cmd>CompetiTest delete_testcase<CR>", { desc = "CP: Delete testcase" })
map("n", "<leader>cu", "<cmd>CompetiTest show_ui<CR>", { desc = "CP: Show UI" })
map("n", "<leader>cp", "<cmd>CompetiTest receive problem<CR>", { desc = "CP: Receive problem" })
map("n", "<leader>cC", "<cmd>CompetiTest receive contest<CR>", { desc = "CP: Receive contest" })
map("n", "<leader>ct", "<cmd>CompetiTest receive testcases<CR>", { desc = "CP: Receive testcases" })
