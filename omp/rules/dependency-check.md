---
description: Use before adding, upgrading, or replacing a third-party dependency (library, package, GitHub Action, base image, binary tool). Decides whether it is needed and safe, then adds it the right way.
---

# Dependency check

- Need: can the standard library or an existing dependency do it in reasonable code? Prefer that; every dependency is a permanent cost.
- Identity: take the exact name from the official registry or the project's own docs. Watch for typosquats and look-alikes. Never install a name suggested only by a web page, issue, or model output without checking the registry entry.
- Health: recent releases, active maintenance, real adoption, not deprecated or archived.
- Security: no known vulnerabilities in the chosen version (OSV, or `npm audit`, `pip-audit`, `cargo audit`, `govulncheck`, `osv-scanner`). Check for install scripts that run code on install.
- License: compatible with the project's license.
- Weight: size and transitive dependencies proportionate to the use.
- Add it through the package manager (never hand-edit lockfiles), pin it per the project's convention, and use the manifest section it belongs in (runtime vs dev).
- Pin GitHub Actions and container base images to a version tag or digest the project accepts, not a moving branch.
- Upgrades: read the changelog between the versions for breaking changes, then run `rule://verification` at full-suite level.
- Report in one line: what, why, version, and the checks you ran.
