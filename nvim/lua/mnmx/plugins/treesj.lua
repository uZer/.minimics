-- Treesitter-based split/join. Used only for YAML, where it converts
-- flow style (`key: [a, b]`, `key: {a: 1}`) to block style (`- a` lines)
-- and back. Other filetypes keep mini.splitjoin on the same keys.
return {
  "Wansmer/treesj",
  dependencies = { "nvim-treesitter/nvim-treesitter" },
  ft = { "yaml", "yaml.ansible", "yaml.docker-compose", "yaml.gitlab", "yaml.helm-values" },
  opts = {
    use_default_keymaps = false,
    max_join_length = 1000,
  },
  config = function(_, opts)
    local tsj = require("treesj")
    tsj.setup(opts)

    local function map(buf)
      local o = { buffer = buf, silent = true }
      vim.keymap.set("n", "<leader>sj", tsj.toggle, vim.tbl_extend("force", o, { desc = "Toggle YAML flow/block" }))
      vim.keymap.set("n", "<leader>ss", tsj.split, vim.tbl_extend("force", o, { desc = "YAML to block style" }))
      vim.keymap.set("n", "<leader>sJ", tsj.join, vim.tbl_extend("force", o, { desc = "YAML to flow style" }))
    end

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("mnmx_treesj_yaml", { clear = true }),
      pattern = { "yaml", "yaml.*" },
      callback = function(ev) map(ev.buf) end,
    })
    -- The buffer that triggered lazy-loading already fired FileType.
    if vim.bo.filetype:match("^yaml") then map(0) end
  end,
}
