; MDX injection query (markdown level).
;
; Applied per-buffer via `vim.treesitter.get_parser(buf, "markdown", { injections = ... })`
; so it only affects `mdx` buffers — plain markdown buffers keep the runtime
; queries untouched.
;
; MDX is markdown + JSX: everything the markdown parser sees is markdown,
; except JSX constructs, which are javascript. Notably, HTML in MDX is JSX,
; so there is no `html` injection at the markdown level (the builtin markdown
; query injects html into `html_block`; MDX instead injects javascript into
; JSX component blocks).

;; Code fences → the fence language
(fenced_code_block
  (info_string (language) @injection.language)
  (code_fence_content) @injection.content)

;; Frontmatter → yaml / toml
((minus_metadata) @injection.content
  (#set! injection.language "yaml")
  (#offset! @injection.content 1 0 -1 0)
  (#set! injection.include-children))

((plus_metadata) @injection.content
  (#set! injection.language "toml")
  (#offset! @injection.content 1 0 -1 0)
  (#set! injection.include-children))

;; Inline markdown → markdown_inline, except MDX-only constructs
;; (import/export statements and JSX expression paragraphs), which are
;; claimed by the javascript patterns below.
([(inline) (pipe_table_cell)] @injection.content
  (#set! injection.language "markdown_inline")
  (#not-lua-match? @injection.content "^%s*import%s")
  (#not-lua-match? @injection.content "^%s*export%s")
  (#not-lua-match? @injection.content "^%s*%{"))

;; MDX: import statements → javascript
((inline) @injection.content
  (#lua-match? @injection.content "^%s*import%s")
  (#set! injection.language "javascript"))

;; MDX: export statements → javascript
((inline) @injection.content
  (#lua-match? @injection.content "^%s*export%s")
  (#set! injection.language "javascript"))

;; MDX: JSX expression container on its own paragraph → javascript
((paragraph (inline) @injection.content)
  (#lua-match? @injection.content "^%s*%{.-%}%s*$")
  (#set! injection.language "javascript"))

;; MDX: JSX component blocks (uppercase first tag) → javascript.
;; Lowercase tags (<div>, <br>) stay unhighlighted as JSX rather than being
;; injected as html — in MDX they are JSX elements too, but treating plain
;; HTML blocks as javascript is lossless enough at the syntax level and keeps
;; one consistent tree per block.
((html_block) @injection.content
  (#lua-match? @injection.content "^%s*<[A-Z]")
  (#set! injection.language "javascript")
  (#set! injection.include-children))
