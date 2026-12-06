return {
  {
    "linrongbin16/lsp-progress.nvim",
    config = function()
      require("lsp-progress").setup({})

      -- listen for LSP progress updates and refresh lualine
      local group = vim.api.nvim_create_augroup("lualine_augroup", { clear = true })
      vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "LspProgressStatusUpdated",
        callback = function()
          require("lualine").refresh()
        end,
      })
    end,
  },
  {
    "nvim-lualine/lualine.nvim",
    dependencies = {
      "ojroques/nvim-bufdel",
      "lewis6991/gitsigns.nvim",
      "mfussenegger/nvim-lint",
    },
    opts = function()
      -- define diff source safely
      local function diff_source()
        local signs = vim.b.gitsigns_status_dict
        if signs then
          return {
            added = signs.added,
            modified = signs.changed,
            removed = signs.removed,
          }
        end
        return nil
      end

      -- linter display helper
      local function active_linters()
        local lint = require("lint")
        local linters = lint._resolve_linter_by_ft(vim.bo.filetype)
        if not linters or #linters == 0 then
          return ""
        end
        return table.concat(linters, "  ")
      end

      -- LSP progress display helper
      local function lsp_status()
        return require("lsp-progress").progress()
      end

      -- yamlls matched JSON schema helper
      -- asks yamlls asynchronously and caches the result in vim.b.yaml_schema
      local function update_yaml_schema(bufnr)
        local client = vim.lsp.get_clients({ bufnr = bufnr, name = "yamlls" })[1]
        if not client then
          return
        end
        client:request("yaml/get/jsonSchema", { vim.uri_from_bufnr(bufnr) }, function(err, result)
          if err or not vim.api.nvim_buf_is_valid(bufnr) then
            return
          end
          local names = {}
          for _, schema in ipairs(result or {}) do
            -- schemastore matches have a name, modeline ones only an uri
            table.insert(names, schema.name or vim.fn.fnamemodify(schema.uri, ":t"))
          end
          local value = table.concat(names, ", ")
          if vim.b[bufnr].yaml_schema ~= value then
            vim.b[bufnr].yaml_schema = value
            require("lualine").refresh()
          end
        end, bufnr)
      end

      vim.api.nvim_create_autocmd({ "LspAttach", "BufEnter", "BufWritePost", "DiagnosticChanged" }, {
        group = vim.api.nvim_create_augroup("lualine_yaml_schema", { clear = true }),
        callback = function(args)
          update_yaml_schema(args.buf)
        end,
      })

      local function yaml_schema()
        return vim.b.yaml_schema or ""
      end

      return {
        options = {
          component_separators = { left = "", right = "" },
          section_separators = { left = "", right = "" },
          disable_filetypes = {
            "NvimTree",
            "lazy",
            "mason",
            "_.*",
            "AgenticChat",
            "AgenticInput",
            "AgenticCode",
            "AgenticFiles",
            "AgenticDiagnostics",
          },
          extensions = { "lazy", "nvim-tree", "mason" },
          ignore_focus = { "NvimTree", "lazy", "mason", "_.*" },
          theme = "pywal16-nvim",
          globalstatus = true,
        },

        sections = {
          lualine_a = {
            "mode",
          },
          lualine_b = {
            -- {
            --   'branch'
            -- },
            {
              "diff",
              source = diff_source,
            },
          },
          lualine_c = {},
          lualine_x = {
            {
              "filename",
              path = 3,
              newfile_status = true,
            },
          },
          lualine_y = {
            "fileformat",
            "encoding",
          },
          lualine_z = {
            "selectioncount",
            "searchcount",
            "progress",
            "location",
          },
        },

        tabline = {
          lualine_a = {
            {
              "buffers",
              filetype_names = { NvimTree = "", mason = "", lazy = "" },
              mode = 2,
              symbols = { alternate_file = "" },
            },
          },
          lualine_x = {
            {
              "diagnostics",
              sources = { "nvim_diagnostic" },
              always_visible = false,
            },
            {
              lsp_status,
              icon = { "", align = "left" },
            },
          },
          lualine_y = {
            {
              active_linters,
              icon = { "󰱺", align = "left" },
            },
          },
          lualine_z = {
            {
              yaml_schema,
              icon = { "", align = "left" },
            },
            {
              "filetype",
              icon = { align = "left" },
            },
          },
        },
      }
    end,
  },
}
