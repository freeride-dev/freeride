# Flattens a JSON file into one line per value: its path, a tab, the value.
#   {"freeride": {"autoUpdate": true}}  ->  freeride|autoUpdate<TAB>true
#   {"a": [{"v": "1"}]}                 ->  a|0|v<TAB>1
# Strings keep their escapes; objects and arrays print nothing themselves.
# Plain POSIX awk (macOS, Linux, Git Bash), so the plugin needs nothing
# installed. Used by update-state.sh to read Claude Code's plugin files.
{ s = s $0 "\n" }
END {
  n = length(s); depth = 0; key = ""; i = 1
  while (i <= n) {
    c = substr(s, i, 1)
    if (c == "\"") {
      j = i + 1; str = ""
      while (j <= n) {
        d = substr(s, j, 1)
        if (d == "\\") { str = str substr(s, j, 2); j += 2; continue }
        if (d == "\"") break
        str = str d; j++
      }
      i = j + 1
      k = i
      while (k <= n && substr(s, k, 1) ~ /[ \t\r\n]/) k++
      if (substr(s, k, 1) == ":") { key = str; i = k + 1; continue }
      emit(str); continue
    }
    if (c == "{" || c == "[") {
      depth++; path[depth] = key; kind[depth] = c
      if (c == "[") { idx[depth] = 0; key = "0" } else key = ""
      i++; continue
    }
    if (c == "}" || c == "]") { if (depth > 0) depth--; i++; continue }
    if (c == ",") {
      if (kind[depth] == "[") { idx[depth]++; key = idx[depth] "" } else key = ""
      i++; continue
    }
    if (c ~ /[-0-9a-z]/) {
      j = i
      while (j <= n && substr(s, j, 1) ~ /[-+.0-9a-zA-Z]/) j++
      emit(substr(s, i, j - i)); i = j; continue
    }
    i++
  }
}
function emit(v,   p, d) {
  p = ""
  for (d = 2; d <= depth; d++) p = p path[d] "|"
  print p key "\t" v
}
