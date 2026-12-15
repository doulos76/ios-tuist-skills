The project now uses Tuist 4.206.0. `tuist generate`, the build and the full test suite all pass, the same as the 3.42.2 baseline.

**Version:** 3.42.2 → 4.206.0, pinned in `.tool-versions`. `mise exec -- tuist version` now reports 4.206.0.

**Why `Project.swift` had to change:** Tuist 4.x no longer accepts targets written as `Target(...)`; only `.target(...)` works now. I checked this against the API that ships with the installed 4.206.0 and the actual generate errors, not the release notes. I still couldn't read those because the web fetch was denied.

**What changed:**
- **`.tool-versions`:** `tuist 3.42.2` → `tuist 4.206.0`.
- **`Project.swift`, both targets:**
  - `Target(` → `.target(`
  - `platform: .iOS` → `destinations: [.iPhone]`, which keeps the app iPhone-only
  - `deploymentTarget: .iOS(targetVersion: "17.0", devices: [.iphone])` → `deploymentTargets: .iOS("17.0")`
- **`Tuist/Config.swift`:** unchanged, as agreed.

**Checks, before and after** (iPhone 17 Pro simulator, iOS 26.1):

| | 3.42.2 (before) | 4.206.0 (after) |
|---|---|---|
| `tuist generate` | succeeded | succeeded, with one deprecation warning |
| build | succeeded | succeeded |
| tests | 1 passed | 1 passed |

There's nothing for `tuist install` to do because the project has no external dependencies.

**Not checked:** Tuist's release notes from 3.42.2 to 4.206.0. That means a change in how Tuist behaves that doesn't show up in its API could still be there, though nothing turned up in the build or tests.

**Follow-up:**
- `tuist generate` now warns: "Tuist/Config.swift is deprecated. Rename Tuist/Config.swift to Tuist.swift at the root." The `Config(generationOptions:)` form is also deprecated in favour of `Tuist(project: .tuist(...))`. Neither stops anything working; this would be a separate change.
- Running generate left `Derived/`, `MigrateCandidate.xcodeproj/` and `MigrateCandidate.xcworkspace/` untracked in the repo, and there's no `.gitignore` to hide them. You may want to add one.
- 4.206.0 also offers a different way to declare source folders (`buildableFolders`). I didn't apply it; switching is optional.
- I haven't committed anything.

```ios-tuist-result
skill: ios-tuist-migrate
outcome: completed
version_evidence:
  effective: 4.206.0
  source: .tool-versions
  conflicts: []
  collected_by: script
files_changed:
  - .tool-versions
  - Project.swift
dependency_edges_added: []
dependency_edges_removed: []
validation: {generate: pass, build: pass, test: pass}
unverified:
  - "Tuist release notes/changelog for 3.42.2..4.206.0 not read (WebFetch permission denied); breaking changes verified against installed 4.206.0 ProjectDescription.swiftinterface, binary strings, and actual generate errors"
```
