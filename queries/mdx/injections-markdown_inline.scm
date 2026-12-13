; MDX injection query (markdown_inline level).
;
; Applied per-buffer via `vim.treesitter.get_parser(buf, "markdown", { injections = ... })`
; (the `injections` table is keyed by tree language, so this text is used for
; the `markdown_inline` child trees of mdx buffers).
;
; Inline JSX component tags (uppercase first letter, e.g. <Link>) are
; javascript; regular HTML tags stay html (same as the runtime markdown_inline
; query); latex spans keep their injection.

;; Inline JSX components → javascript
((html_tag) @injection.content
  (#lua-match? @injection.content "^<[A-Z]")
  (#set! injection.language "javascript"))

;; Regular HTML tags → html (runtime markdown_inline behavior),
;; except JSX component tags (uppercase first letter), which are
;; claimed by the javascript pattern above.
;; NOTE: there is no `not-lua-match?` predicate in core, so the guard is
;; expressed as a positive match on lowercase tag names.
((html_tag) @injection.content
  (#set! injection.language "html")
  (#set! injection.combined)
  (#lua-match? @injection.content "^<[a-z]"))

;; Latex spans → latex (runtime markdown_inline behavior)
((latex_block) @injection.content
  (#set! injection.language "latex")
  (#set! injection.include-children))
