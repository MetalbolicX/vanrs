// safeUrl - URL scheme sanitizer for untrusted strings bound to URL-bearing
// attributes (href, src, action, formaction, xlink:href).
// Rules:
//   - Strips ASCII control characters (0x00-0x1F and 0x7F) from the input,
//     mirroring how browsers normalize schemes (j\tava\tscript: parses
//     as javascript:).
//   - Trims surrounding ASCII whitespace.
//   - If empty after normalization, returns "".
//   - If no scheme is detected (no : before the first /, ?, or #), returns
//     the trimmed string (relative URLs and anchors are allowed).
//   - Allowlists http, https, mailto, tel, ftp, ftps.
//   - Allows data:image/* (legitimate inlined image URIs).
//   - Anything else (including javascript:, vbscript:, file:, data:text/*,
//     data:application/*, and unknown schemes) is neutralized to "".
// Note: callers should treat the "" return as "do not render". This helper
// is opt-in; VanRs never sanitizes implicitly.

let safeUrl: string => string