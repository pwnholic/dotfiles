---
description: Debugger statements or debug dumps written into source files.
condition:
  - '\bdbg!\('
  - '(?m)^[ \t]*debugger;?[ \t]*$'
  - '\bpdb\.set_trace\(\)'
  - '\bbreakpoint\(\)'
  - '\bimport\s+(?:ipdb|pdb|pudb)\b'
  - '\bbinding\.(?:pry|irb)\b'
  - '\b(?:var_dump|dd)\('
  - '\bconsole\.(?:trace|table)\('
scope: "tool:edit, tool:write"
interruptMode: never
repeatMode: after-gap
---

Check whether this debug output belongs in the finished code. Remove temporary breakpoints and dumps before completion. Prefer the debugger for inspection.
