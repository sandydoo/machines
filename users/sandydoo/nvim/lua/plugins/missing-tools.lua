-- Tools come from Nix, so a configured linter or formatter may not be installed.
-- Skip those quietly instead of reporting ENOENT or "unavailable".
local function linter_installed(name)
  local linter = require("lint").linters[name]
  if type(linter) == "function" then
    linter = linter()
  end
  local cmd = type(linter) == "table" and linter.cmd
  if type(cmd) == "function" then
    cmd = cmd()
  end
  return type(cmd) == "string" and vim.fn.executable(cmd) == 1
end

return {
  {
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      opts.linters = opts.linters or {}
      for _, names in pairs(opts.linters_by_ft or {}) do
        for _, name in ipairs(names) do
          local linter = opts.linters[name] or {}
          if type(linter) == "table" then
            local condition = linter.condition
            linter.condition = function(ctx)
              return linter_installed(name) and (condition == nil or condition(ctx))
            end
            opts.linters[name] = linter
          end
        end
      end
    end,
  },
  {
    "stevearc/conform.nvim",
    opts = { notify_no_formatters = false },
  },
}
