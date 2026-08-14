open Test
open Assertions

// safeUrl - URL scheme sanitizer for untrusted strings bound to URL-bearing
// attributes (href, src, action, formaction, xlink:href).
// Contract:
//   - Safe schemes (http, https, mailto, tel, ftp, ftps) and relative
//     URLs (no scheme) pass through unchanged.
//   - data:image/* is allowed (legitimate inlined image URIs).
//   - javascript:, vbscript:, file:, data:text/*, data:application/*,
//     unknown schemes, and control-char tricks (java\tscript:,
//     java\nscript:) are neutralized to "".
//   - Empty / whitespace-only input returns "".

test("safeUrl: http url passes through unchanged", () => {
  isTextEqualTo("http://example.com", VanRs.safeUrl("http://example.com"))
})

test("safeUrl: https url passes through unchanged", () => {
  isTextEqualTo("https://example.com/path?q=1#anchor", VanRs.safeUrl("https://example.com/path?q=1#anchor"))
})

test("safeUrl: mailto passes through unchanged", () => {
  isTextEqualTo("mailto:a@b.com", VanRs.safeUrl("mailto:a@b.com"))
})

test("safeUrl: tel passes through unchanged", () => {
  isTextEqualTo("tel:+1234567890", VanRs.safeUrl("tel:+1234567890"))
})

test("safeUrl: ftp and ftps pass through unchanged", () => {
  isTextEqualTo("ftp://files.example.com/a", VanRs.safeUrl("ftp://files.example.com/a"))
  isTextEqualTo("ftps://files.example.com/a", VanRs.safeUrl("ftps://files.example.com/a"))
})

test("safeUrl: relative path is allowed", () => {
  isTextEqualTo("/relative/path", VanRs.safeUrl("/relative/path"))
})

test("safeUrl: hash-only anchor is allowed", () => {
  isTextEqualTo("#anchor", VanRs.safeUrl("#anchor"))
})

test("safeUrl: dot-relative path is allowed", () => {
  isTextEqualTo("./foo", VanRs.safeUrl("./foo"))
})

test("safeUrl: query-only string is allowed", () => {
  isTextEqualTo("?q=1", VanRs.safeUrl("?q=1"))
})

test("safeUrl: javascript: scheme is neutralized", () => {
  isTextEqualTo("", VanRs.safeUrl("javascript:alert(1)"))
})

test("safeUrl: JavaScript: (case-insensitive) is neutralized", () => {
  isTextEqualTo("", VanRs.safeUrl("JavaScript:alert(1)"))
})

test("safeUrl: java\\tscript: (tab trick) is neutralized", () => {
  isTextEqualTo("", VanRs.safeUrl("java\tscript:alert(1)"))
})

test("safeUrl: java\\nscript: (newline trick) is neutralized", () => {
  isTextEqualTo("", VanRs.safeUrl("java\nscript:alert(1)"))
})

test("safeUrl: java\\rscript: (carriage return trick) is neutralized", () => {
  isTextEqualTo("", VanRs.safeUrl("java\rscript:alert(1)"))
})

test("safeUrl: whitespace-padded javascript: is neutralized", () => {
  isTextEqualTo("", VanRs.safeUrl("   javascript:alert(1)   "))
})

test("safeUrl: vbscript: scheme is neutralized", () => {
  isTextEqualTo("", VanRs.safeUrl("vbscript:msgbox(1)"))
})

test("safeUrl: file: scheme is neutralized", () => {
  isTextEqualTo("", VanRs.safeUrl("file:///etc/passwd"))
})

test("safeUrl: data:text/html is neutralized", () => {
  isTextEqualTo("", VanRs.safeUrl("data:text/html,<script>alert(1)</script>"))
})

test("safeUrl: data:application/javascript is neutralized", () => {
  isTextEqualTo("", VanRs.safeUrl("data:application/javascript,alert(1)"))
})

test("safeUrl: data:image/png base64 is allowed", () => {
  let png = "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII="
  isTextEqualTo(png, VanRs.safeUrl(png))
})

test("safeUrl: data:image/svg+xml is allowed", () => {
  let svg = "data:image/svg+xml;base64,PHN2Zy8+"
  isTextEqualTo(svg, VanRs.safeUrl(svg))
})

test("safeUrl: unknown scheme is neutralized", () => {
  isTextEqualTo("", VanRs.safeUrl("custom-scheme:value"))
})

test("safeUrl: empty input returns empty", () => {
  isTextEqualTo("", VanRs.safeUrl(""))
})

test("safeUrl: whitespace-only input returns empty", () => {
  isTextEqualTo("", VanRs.safeUrl("   "))
})

test("safeUrl: leading control char + javascript: is neutralized", () => {
  isTextEqualTo("", VanRs.safeUrl("\x00javascript:alert(1)"))
})

test("safeUrl: NUL byte inside scheme is neutralized", () => {
  isTextEqualTo("", VanRs.safeUrl("java\x00script:alert(1)"))
})

test("safeUrl: COLON before path slash is treated as no-scheme (relative)", () => {
  isTextEqualTo("/path:with-colon", VanRs.safeUrl("/path:with-colon"))
})

test("safeUrl: trailing query with allowed scheme preserves query", () => {
  isTextEqualTo("https://x.com/p?z=s", VanRs.safeUrl("https://x.com/p?z=s"))
})

test("safeUrl: case-insensitive data: scheme is handled (data:text blocked)", () => {
  isTextEqualTo("", VanRs.safeUrl("DATA:text/html,<script>alert(1)</script>"))
})

test("safeUrl: case-insensitive data: scheme allows data:image/png", () => {
  let png = "DATA:image/png;base64,AAAA"
  isTextEqualTo(png, VanRs.safeUrl(png))
})

test("safeUrl: does not mutate URLs that contain 'javascript' later in the path", () => {
  isTextEqualTo(
    "https://example.com/path?q=javascript:alert(1)",
    VanRs.safeUrl("https://example.com/path?q=javascript:alert(1)"),
  )
})