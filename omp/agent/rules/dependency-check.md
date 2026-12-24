---
description: Use before adding, replacing or upgrading packages, actions, images or binaries.
---

# Dependency check

- Confirm a real gap in the standard library and existing dependencies.
- Verify the exact package, publisher and release against the official registry or project. Check maintenance, adoption, deprecation, license, size and transitive cost.
- Check the selected version for known vulnerabilities using OSV, NVD or the ecosystem audit tool. Inspect installation scripts. Report unavailable checks and resolve material uncertainty before adoption.
- Use the project's package manager, manifest section and pinning policy. Generate lockfiles through tooling. Pin CI actions to accepted release tags or immutable revisions.
- Review breaking changes for upgrades and run full verification per `rule://verification`.
- Report the dependency, version, justification and check results.
