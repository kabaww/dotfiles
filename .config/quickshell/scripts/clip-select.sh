#!/usr/bin/env bash
# Usage: clip-select.sh <row> <text>
# Makes a CopyQ history item the current clipboard. <text> is the (first 400
# chars of the) item as clip-list.sh printed it. Uses <row> if that row still
# holds the text, otherwise searches for it (new copies shift the rows).
# In `copyq eval`, arguments[0] is the script itself.
copyq eval -- '
var row = Number(arguments[1]), want = str(arguments[2]), n = size();
function at(i) { return str(read("text/plain", i)).slice(0, 400); }
if (row < n && at(row) === want) select(row);
else for (var i = 0; i < n; i++) if (at(i) === want) { select(i); break; }
' "$1" "$2"
