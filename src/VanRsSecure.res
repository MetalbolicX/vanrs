let isControl = (code: int): bool => code < 0x20 || code == 0x7f

let isAsciiWhitespace = (code: int): bool =>
  code == 0x20 || code == 0x09 || code == 0x0a || code == 0x0d

let charCodeAt = (s: string, i: int): int => {
  switch String.charCodeAt(s, i) {
  | Some(code) => code
  | None => -1
  }
}

let toLowerCode = (code: int): int =>
  if code >= 0x41 && code <= 0x5a {
    code + 0x20
  } else {
    code
  }

let stripControls = (raw: string): string => {
  let len = String.length(raw)
  let buf = ref("")
  for i in 0 to len - 1 {
    let code = charCodeAt(raw, i)
    if !isControl(code) {
      buf := buf.contents ++ Js.String2.fromCharCode(code)
    }
  }
  buf.contents
}

let trimAscii = (s: string): string => {
  let len = String.length(s)

  let mutStart = ref(0)
  let scanningStart = ref(true)
  while mutStart.contents < len && scanningStart.contents {
    if isAsciiWhitespace(charCodeAt(s, mutStart.contents)) {
      mutStart := mutStart.contents + 1
    } else {
      scanningStart := false
    }
  }

  let mutEnd = ref(len)
  let scanningEnd = ref(true)
  while mutEnd.contents > mutStart.contents && scanningEnd.contents {
    if isAsciiWhitespace(charCodeAt(s, mutEnd.contents - 1)) {
      mutEnd := mutEnd.contents - 1
    } else {
      scanningEnd := false
    }
  }

  String.slice(s, ~start=mutStart.contents, ~end=mutEnd.contents)
}

let lowerAscii = (s: string): string => {
  let len = String.length(s)
  let buf = ref("")
  for i in 0 to len - 1 {
    buf := buf.contents ++ Js.String2.fromCharCode(toLowerCode(charCodeAt(s, i)))
  }
  buf.contents
}

let _ignored = lowerAscii

type schemeParse =
  | NoScheme
  | HasScheme(string)

let parseScheme = (cleaned: string): schemeParse => {
  let len = String.length(cleaned)
  let colonAt = ref(-1)
  let scanning = ref(true)
  let i = ref(0)
  while i.contents < len && scanning.contents {
    let c = cleaned->Js.String2.charAt(i.contents)
    if c === ":" {
      colonAt := i.contents
      scanning := false
    } else if c === "/" || c === "?" || c === "#" {
      scanning := false
    } else {
      i := i.contents + 1
    }
  }

  if colonAt.contents <= 0 {
    NoScheme
  } else {
    HasScheme(String.slice(cleaned, ~start=0, ~end=colonAt.contents))
  }
}

let equalsIgnoreCase = (a: string, literal: string): bool => {
  let alen = String.length(a)
  let blen = String.length(literal)
  if alen !== blen {
    false
  } else {
    let mut = ref(true)
    let k = ref(0)
    while k.contents < alen && mut.contents {
      if toLowerCode(charCodeAt(a, k.contents)) !== toLowerCode(charCodeAt(literal, k.contents)) {
        mut := false
      } else {
        k := k.contents + 1
      }
    }
    mut.contents
  }
}

let startsWithIgnoreCase = (s: string, prefix: string): bool => {
  let slen = String.length(s)
  let plen = String.length(prefix)
  if slen < plen {
    false
  } else {
    let mut = ref(true)
    let k = ref(0)
    while k.contents < plen && mut.contents {
      if toLowerCode(charCodeAt(s, k.contents)) !== toLowerCode(charCodeAt(prefix, k.contents)) {
        mut := false
      } else {
        k := k.contents + 1
      }
    }
    mut.contents
  }
}

let isAllowedScheme = (scheme: string): bool =>
  equalsIgnoreCase(scheme, "http") ||
  equalsIgnoreCase(scheme, "https") ||
  equalsIgnoreCase(scheme, "mailto") ||
  equalsIgnoreCase(scheme, "tel") ||
  equalsIgnoreCase(scheme, "ftp") ||
  equalsIgnoreCase(scheme, "ftps")

let isDataImage = (normalized: string): bool =>
  startsWithIgnoreCase(normalized, "data:image/")

let safeUrl = (raw: string): string => {
  let cleaned = raw->stripControls->trimAscii
  if String.length(cleaned) == 0 {
    ""
  } else {
    switch parseScheme(cleaned) {
    | NoScheme => cleaned
    | HasScheme(scheme) =>
      if isAllowedScheme(scheme) {
        cleaned
      } else if equalsIgnoreCase(scheme, "data") && isDataImage(cleaned) {
        cleaned
      } else {
        ""
      }
    }
  }
}