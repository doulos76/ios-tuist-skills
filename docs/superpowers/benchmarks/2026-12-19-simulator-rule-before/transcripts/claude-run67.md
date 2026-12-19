The project now uses Tuist 4.206.0, and it generates, builds and passes its test on the new version. Only `.tool-versions` and `Project.swift` changed; nothing is committed.

**Version:** Tuist 3.42.2 → 4.206.0, pinned in `.tool-versions`.

**Why `Project.swift` had to change:** Tuist 4 no longer has the `Target(...)` form `Project.swift` used. Running 4.206.0 on the old file failed with "extra arguments at positions #1…#7 in call" at both targets. I checked this against the 4.206.0 toolchain on your machine, because I couldn't fetch Tuist's online release notes (permission was denied).

**Pin updated:**
- `.tool-versions`: `tuist 3.42.2` → `tuist 4.206.0` (there are no other pins: no CI, `.mise.toml` or `.tuist-version`)

**Changes to `Project.swift`**, in both the `App` and `AppTests` targets:
- `Target(` → `.target(`
- `platform: .iOS` → `destinations: [.iPhone]`
- `deploymentTarget: .iOS(targetVersion: "17.0", devices: [.iphone])` → `deploymentTargets: .iOS("17.0")`
- Nothing else changed.

The app is still iPhone-only on iOS 17.0, with no Mac Catalyst and no "Designed for iPhone/iPad" on Mac.

**Validation (iPhone 17 Pro simulator, iOS 26.1):**

| Step | Before (3.42.2) | After (4.206.0) |
|---|---|---|
| `tuist generate` | succeeded | succeeded, with a warning that `Config.swift` is deprecated |
| Build | succeeded | succeeded |
| Tests | 1 passed | 1 passed |

`tuist install` doesn't apply because the project has no package dependencies. I deleted the generated Xcode workspace and project files and the scratch copy, so the working tree only shows the two edited files.

**Not verified:** Tuist's 3→4 release notes themselves. I worked from the installed 4.206.0 toolchain and test runs instead.

**Follow-ups:**
- **`Tuist/Config.swift`:** 4.206.0 still reads it but prints a deprecation warning on every generate. You can rename it to `Tuist.swift` at the project root as a separate change.
- **New "Generate Project" scheme:** Tuist 4 adds one to the workspace automatically. It doesn't affect the `App` scheme or CI.
- **Buildable folders:** Tuist 4 can replace the `sources:` lists with buildable folders. That's a style choice, not a requirement, so I didn't apply it.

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
  - "Tuist 3->4 release notes not fetched (WebFetch permission denied); breaking changes verified against the installed 4.206.0 ProjectDescription API and generate runs instead"
```
