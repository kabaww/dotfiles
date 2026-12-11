#!/usr/bin/env bash
# Prints the most recent text clipboard items from CopyQ as a JSON array: [{"i":0,"t":"..."}]
copyq eval -- '
var out = [], n = size();
for (var i = 0; i < n && out.length < 40; i++) {
  var t = str(read("text/plain", i));
  if (t.trim().length) out.push({ i: i, t: t.slice(0, 400) });
}
print(JSON.stringify(out));
' 2>/dev/null || echo '[]'
