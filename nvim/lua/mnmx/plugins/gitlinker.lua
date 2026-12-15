return {
  "linrongbin16/gitlinker.nvim",
  cmd = "GitLink",
  opts = function()
    -- String-template router (gitlinker.routers was removed upstream)
    local function gitlab(kind)
      return "https://{_A.HOST}/{_A.ORG}/{_A.REPO}/" .. kind .. "/{_A.REV}/{_A.FILE}"
        .. "#L{_A.LSTART}{(_A.LEND > _A.LSTART and ('-' .. _A.LEND) or '')}"
    end
    return {
      router = {
        browse = {
          ["^gitlab%.dnm%.radiofrance%.fr"] = gitlab("blob"),
        },
        blame = {
          ["^gitlab%.dnm%.radiofrance%.fr"] = gitlab("blame"),
        },
      },
      -- Neovim ≥ 0.10 native osc52
      clipboard_override = function(url)
        require("vim.ui.clipboard.osc52").copy("+")({ url })
      end,
    }
  end,
  keys = {
    { "gy", "<cmd>GitLink<cr>", mode = { "n", "v" }, desc = "Yank git link" },
    { "gY", "<cmd>GitLink!<cr>", mode = { "n", "v" }, desc = "Open git link" },
    { "gb", "<cmd>GitLink! blame<cr>", mode = { "n", "v" }, desc = "Open git blame link" },
  },
}
