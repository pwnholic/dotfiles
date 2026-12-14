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

A stub or placeholder was written. Implement it before reporting the work as done. If it is intentional (an abstract base method, an interface the user asked to stub), say so in your summary and never describe the feature as complete.
