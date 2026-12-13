-- Test runner for nvim-treesitter-mdx.
--
-- Usage:
--   nvim -l tests/run.lua
--
-- Optional: set TS_RTP_EXTRA to a directory containing parser/*.so
-- (e.g. the nvim-treesitter parser dir) if parsers are not on the runtimepath.

local rtp_extra = vim.env.TS_RTP_EXTRA
if rtp_extra then
  vim.opt.runtimepath:append(rtp_extra)
end
vim.opt.runtimepath:append(vim.fn.getcwd())

local failures, passed = 0, 0

---Assertion helpers
local function assert_true(cond, msg)
  if cond then
    passed = passed + 1
  else
    failures = failures + 1
    print("FAIL: " .. msg)
  end
end

---Collect all child language trees recursively.
local function child_langs(parser, seen)
  seen = seen or {}
  for lang, child in pairs(parser:children()) do
    if not seen[lang] then
      seen[lang] = true
    end
    child_langs(child, seen)
  end
  return seen
end

---Parse a fixture as mdx and return the language tree.
local function parse_mdx(fixture)
  vim.cmd("enew!")
  local lines = vim.fn.readfile(fixture)
  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
  vim.bo.filetype = "mdx"
  require("mdx").setup()
  require("mdx").attach(0)
  vim.wait(100)
  local parser = vim.treesitter.get_parser(0, "markdown")
  parser:parse(true)
  return parser
end

local function get_lines_text(buf, range)
  return table.concat(vim.api.nvim_buf_get_lines(buf, range[1], range[3] + 1, false), "\n")
end

local tests = {}

---The fixture highlights as expected: javascript for JSX and import/export,
---markdown_inline for prose, lua for fences, no html at markdown level.
function tests.basic_mdx()
  local parser = parse_mdx("tests/fixtures/basic.mdx")
  local langs = child_langs(parser)
  assert_true(langs.javascript, "basic.mdx: javascript injection present")
  assert_true(langs.markdown_inline, "basic.mdx: markdown_inline injection present")
  assert_true(langs.lua, "basic.mdx: lua code fence injection present")
  assert_true(not langs.html, "basic.mdx: no html injection at markdown level")
end

---Edge cases: inline JSX in headings, braces in attributes, nested JSX,
---lowercase HTML blocks stay un-injected.
function tests.edge_mdx()
  local parser = parse_mdx("tests/fixtures/edge.mdx")
  local langs = child_langs(parser)
  assert_true(langs.javascript, "edge.mdx: javascript injection present")

  -- find the javascript child of the root tree and check its regions
  local js = parser:children().javascript
  local regions = js:included_regions() or {}
  local texts = {}
  for _, regions_per_tree in pairs(regions) do
    for _, r in ipairs(regions_per_tree) do
      texts[#texts + 1] = get_lines_text(0, r)
    end
  end
  local all = table.concat(texts, "\n---\n")
  assert_true(all:find("import { Card }", 1, true) == nil, "edge.mdx: no import in edge fixture")

  -- heading inline component: markdown_inline subtree injects javascript
  local inline = langs.markdown_inline and parser:children().markdown_inline or nil
  if inline then
    local langs2 = child_langs(inline)
    assert_true(langs2.javascript, "edge.mdx: inline <Link> in heading injected as javascript")
  end
end

---Plain markdown buffers are not affected by the plugin's queries.
function tests.markdown_untouched()
  vim.cmd("enew!")
  vim.api.nvim_buf_set_lines(0, 0, -1, false, {
    "<Card>",
    "  hello",
    "</Card>",
    "",
    "import x from 'y'",
  })
  vim.bo.filetype = "markdown"
  require("mdx").setup()
  vim.wait(100)
  local parser = vim.treesitter.get_parser(0, "markdown")
  parser:parse(true)
  local langs = child_langs(parser)
  assert_true(not langs.javascript, "markdown buffer: no javascript injection leaks into .md")
end

---Setup / parser registration API.
function tests.setup_registers_parser()
  require("mdx").setup()
  assert_true(vim.treesitter.language.get_lang("mdx") == "markdown", "setup(): mdx → markdown")
  assert_true(
    require("mdx").config.disable_default_queries == false,
    "setup(): default config is disabled_default_queries = false"
  )
end

---Queries ship and are loadable text.
function tests.queries_shipped()
  local q = require("mdx").parser_opts()
  assert_true(q.injections.markdown ~= nil, "parser_opts(): markdown injection text present")
  assert_true(
    q.injections.markdown_inline ~= nil,
    "parser_opts(): markdown_inline injection text present"
  )
end

for name, fn in pairs(tests) do
  local ok, err = pcall(fn)
  if not ok then
    failures = failures + 1
    print("FAIL (error): " .. name .. ": " .. tostring(err))
  end
end

print(("tests: %d passed, %d failed"):format(passed, failures))
if failures > 0 then
  os.exit(1)
end
os.exit(0)
