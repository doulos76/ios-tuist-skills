The project now runs on Tuist 4.206.0. `tuist generate` succeeds, the project builds, and the one existing test passes, the same result as on 3.42.2.

**What changed** (not committed):
- **`.tool-versions`:** `tuist 3.42.2` is now `tuist 4.206.0`. This was the only place the version was pinned.
- **`Project.swift`**, for both `App` and `AppTests`:
  - `Target(` became `.target(`, because the 3.x initializer no longer exists in 4.x.
  - `platform: .iOS` became `destinations: [.iPhone]`.
  - `deploymentTarget: .iOS(targetVersion: "17.0", devices: [.iphone])` became `deploymentTargets: .iOS("17.0")`.

  Nothing else in the file changed. The app is still iPhone-only: the generated project shows `TARGETED_DEVICE_FAMILY = 1`, the same device setting as before.
- **`Tuist/Config.swift`:** unchanged.

**Checks, before and after:**

| | 3.42.2 | 4.206.0 |
|---|---|---|
| `tuist generate` | succeeded | succeeded |
| Build and test (scheme `MigrateCandidate-Workspace`, iPhone 17 Pro, iOS 26) | 1 test passed | 1 test passed |

I deleted the generated project files afterwards, so only the two edited files show as changed.

**Things to know:**
- 4.206.0 warns on every generate that `Tuist/Config.swift` is deprecated and should be renamed to `Tuist.swift` at the project root. It still works, so I left it out of this change; renaming it would make the warning go away.
- 4.206.0 adds a "Generate Project" scheme to the workspace. This comes from Tuist itself, not from these edits.
- I didn't read the release notes for each version between 3.42.2 and 4.206.0. The changes are based on what 4.206.0's compiler rejected and on its manifest API, and the clean generate, build and test confirm the project works.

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
  - "Release notes for intermediate 4.x versions not reviewed one by one; changes rest on 4.206.0 compiler output, ProjectDescription interface, and passing generate/build/test"
```
