local lang = require("metaory.lang")

return {
  "stevearc/conform.nvim",
  ft = lang.fts_with_format(),
  config = function()
    require("conform").setup({
      formatters_by_ft = lang.formatters_by_ft(),
      formatters = {
        biome = { require_cwd = true },
        -- prettier = {
        --   options = {
        --     ft_parsers = { astro = "astro" },
        --   },
        -- },
        oxfmt = {
          condition = function(_, ctx)
            local bins = vim.fs.find("node_modules", {
              path = ctx.dirname,
              upward = true,
              type = "directory",
              limit = math.huge,
            })
            local local_bin = vim.iter(bins):any(function(dir)
              return vim.fn.executable(dir .. "/.bin/oxfmt") == 1
            end)
            local configured = vim.fs.root(ctx.dirname, {
              ".oxfmtrc.json",
              ".oxfmtrc.jsonc",
              "oxfmt.config.ts",
              "oxfmt.config.mts",
            })
            return local_bin or configured ~= nil
          end,
        },
      },
      format_on_save = function(buf)
        if vim.g.disable_autoformat then
          return
        end
        return { bufnr = buf, timeout_ms = 3000, lsp_format = false }
      end,
    })
  end,
}
