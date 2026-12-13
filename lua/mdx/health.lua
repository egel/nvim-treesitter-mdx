local M = {}

---Check that a treesitter parser is loadable.
---@param lang string
---@return boolean ok
---@return string status human-readable status
local function check_parser(lang)
  local ok, err = pcall(vim.treesitter.language.add, lang)
  if ok then
    return true, ("parser `%s` is loadable"):format(lang)
  end
  return false, ("parser `%s` is not loadable (%s)"):format(lang, err)
end

---Run health checks (invoked via `:checkhealth mdx`).
function M.check()
  local start = vim.health.start or vim.health.report_start
  local ok = vim.health.ok or vim.health.report_ok
  local warn = vim.health.warn or vim.health.report_warn
  local error = vim.health.error or vim.health.report_error

  start("nvim-treesitter-mdx")

  -- Neovim version
  if vim.fn.has("nvim-0.10") == 1 then
    ok("Neovim >= 0.10")
  else
    error("Neovim >= 0.10 is required")
  end

  -- Core parsers: required for any highlighting
  local ok_md, status_md = check_parser("markdown")
  if ok_md then
    ok("markdown: " .. status_md)
  else
    error("markdown: " .. status_md .. " — required, install with `:TSInstall markdown`")
  end

  local ok_inline, status_inline = check_parser("markdown_inline")
  if ok_inline then
    ok("markdown_inline: " .. status_inline)
  else
    error(
      "markdown_inline: "
        .. status_inline
        .. " — required for inline markdown, install with `:TSInstall markdown_inline`"
    )
  end

  -- JS injections: optional but needed for JSX highlighting
  local ok_js, status_js = check_parser("javascript")
  if ok_js then
    ok("javascript: " .. status_js)
  else
    warn(
      "javascript: "
        .. status_js
        .. " — JSX/import/export highlighting will be skipped, install with `:TSInstall javascript`"
    )
  end

  -- Optional parsers used by the bundled queries
  for _, lang in ipairs({ "html", "yaml", "toml", "latex" }) do
    local ok_lang, status_lang = check_parser(lang)
    if ok_lang then
      ok(lang .. ": " .. status_lang)
    else
      warn(lang .. ": " .. status_lang .. " — optional")
    end
  end

  -- Query files reachable on the runtimepath
  if vim.fn.has("nvim-0.10") == 1 then
    local queries = vim.api.nvim_get_runtime_file("queries/mdx/injections.scm", false)
    if #queries > 0 then
      ok("queries found: " .. queries[1])
    else
      error(
        "queries/mdx/injections.scm not found on the runtimepath — plugin installation is broken"
      )
    end
  end

  -- mdx filetype detection
  local ft = vim.filetype.match({ filename = "test.mdx" })
  if ft == "mdx" then
    ok("filetype detection: `*.mdx` → mdx")
  else
    warn("filetype detection: `*.mdx` resolves to '" .. tostring(ft) .. "', expected 'mdx'")
  end
end

return M
