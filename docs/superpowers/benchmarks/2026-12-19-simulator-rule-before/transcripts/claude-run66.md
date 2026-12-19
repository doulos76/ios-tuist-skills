The project now builds and tests on Tuist 4.206.0. Generate, build and the 1 existing test all pass, and the app is still iPhone-only, as it was on 3.42.2. The only changes are `.tool-versions` and `Project.swift`; nothing is committed.

**Version:** Tuist 3.42.2 → 4.206.0, pinned in `.tool-versions`.

**Breaking change applied:** Tuist 4 no longer lets you build a target with `Target(...)`, so `Project.swift` failed to generate on 4.206.0. I couldn't read Tuist's release notes because web access was denied. I confirmed the change from the compiler errors and from the `ProjectDescription` framework installed with 4.206.0.

**Changes made:**
- `.tool-versions`: `tuist 3.42.2` → `tuist 4.206.0`.
- `Project.swift`, for both `App` and `AppTests`:
  - `Target(` became `.target(`.
  - `platform: .iOS` became `destinations: [.iPhone]`, which keeps the app iPhone-only rather than adding iPad, Mac and Vision Pro.
  - `deploymentTarget: .iOS(targetVersion: "17.0", devices: [.iphone])` became `deploymentTargets: .iOS("17.0")`.
  - Nothing else in the file changed.
- `Tuist/Config.swift`: left alone, as agreed.

**Before and after:**

| | 3.42.2 (before) | 4.206.0 (after) |
|---|---|---|
| `tuist generate` | pass | pass, with 1 deprecation warning |
| Build (`App` scheme, iPhone 17 Pro simulator) | pass | pass |
| Tests | 1 passed | 1 passed |
| iPhone-only (`TARGETED_DEVICE_FAMILY`) | 1 | 1 |

There's nothing to `tuist install`, because the project has no package dependencies. I deleted the generated Xcode project, workspace and `Derived/` folder afterwards.

**Follow-up:**
- Every Tuist run now warns: "Tuist/Config.swift is deprecated. Rename Tuist/Config.swift to Tuist.swift at the root." Renaming it would remove the warning, and I can do that as a separate change if you want.
- 4.206.0 also supports `buildableFolders`, a different way to list a target's source folders. It's optional and I didn't apply it.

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
  - Tuist release notes not read (web access denied); breaking changes checked against the installed 4.206.0 ProjectDescription interface and real generate errors instead
```
