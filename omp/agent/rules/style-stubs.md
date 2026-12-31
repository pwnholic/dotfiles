---
description: Stubs, TODO placeholders, and not-implemented errors written in place of real code.
condition:
  - '\braise\s+NotImplementedError\b'
  - '\b(?:todo|unimplemented)!\('
  - '\bNotImplementedException\b'
  - '(?i)\b(?:throw\s+new\s+Error|panic)\(\s*[''"`](?:not implemented|todo|unimplemented)'
  - '\b(?:TODO|FIXME|XXX)\b:?\s*(?:implement|finish|fill in)'
scope: "tool:edit, tool:write"
interruptMode: never
repeatMode: after-gap
---

Replace placeholders with working behavior before claiming completion. Identify intentional scaffolding, including requested stubs and abstract methods, in the summary.
