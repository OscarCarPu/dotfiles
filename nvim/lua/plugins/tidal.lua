return {
  {
    "tidalcycles/vim-tidal",
    ft = "tidal",
    init = function()
      vim.g.tidal_target = "terminal"
      vim.g.tidal_sc_enable = 1
      -- pw-jack: SuperCollider's JACK client goes through PipeWire, like Ardour.
      vim.g.tidal_sc_boot_cmd = "pw-jack sclang " .. vim.fn.stdpath "data" .. "/lazy/vim-tidal/boot.sc"
      vim.g.tidal_no_mappings = 1
    end,
    config = function()
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "tidal",
        callback = function(ev)
          local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, remap = true, desc = "Tidal: " .. desc })
          end

          map({ "n", "i" }, "<C-e>", "<Plug>TidalParagraphSend", "send block")
          map("n", "<leader>tt", "<Plug>TidalParagraphSend", "send block")
          map("n", "<leader>tl", "<Plug>TidalLineSend", "send line")
          map("x", "<leader>tv", "<Plug>TidalRegionSend", "send selection")
          map("n", "<leader>ti", "<cmd>TidalSend1 -- tidal started<cr>", "start Tidal + SuperDirt")
          map("n", "<leader>th", "<cmd>TidalHush<cr>", "hush all")
          for i = 1, 9 do
            map("n", "<leader>t" .. i, "<cmd>TidalSilence " .. i .. "<cr>", "silence d" .. i)
          end

          -- Tweak the next number on the line and re-send the block.
          map("n", "<leader>t+", "<C-a><Plug>TidalParagraphSend", "number up + resend")
          map("n", "<leader>t-", "<C-x><Plug>TidalParagraphSend", "number down + resend")
        end,
      })
    end,
  },
}
