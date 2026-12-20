-- Treesitter-based split/join for every supported language.
-- In YAML it converts flow style (`key: [a, b]`, `key: {a: 1}`) to block
-- style (`- a` lines) and back.
return {
  "Wansmer/treesj",
  dependencies = { "nvim-treesitter/nvim-treesitter" },
  keys = {
    { "<leader>sj", function() require("treesj").toggle() end, desc = "Split/join toggle" },
    { "<leader>ss", function() require("treesj").split() end, desc = "Split node" },
    { "<leader>sJ", function() require("treesj").join() end, desc = "Join node" },
  },
  opts = {
    use_default_keymaps = false,
    max_join_length = 1000,
  },
}
