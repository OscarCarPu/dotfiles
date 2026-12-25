vim.bo.tabstop = 4
vim.bo.shiftwidth = 4
vim.bo.softtabstop = 4
vim.bo.expandtab = true

-- Debug build and run in a reusable split. Buffer-local, so <F5> stays free for other filetypes
vim.keymap.set("n", "<F5>", function()
  vim.cmd.update()
  local src = vim.fn.shellescape(vim.fn.expand "%:p")
  local bin = vim.fn.shellescape(vim.fn.expand "%:p:r")
  local cmd = string.format("rustc -g %s -o %s && RUST_BACKTRACE=1 %s", src, bin, bin)
  require("nvchad.term").runner { pos = "sp", id = "run", cmd = cmd }
end, { desc = "Rust: debug build and run", buffer = true })
