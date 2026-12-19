I haven't changed anything yet. The migration skill I'm following requires you to approve the plan before any edits, so here it is. Your working tree is clean again; I removed the generated files from the baseline run.

## Version context
- **Pinned now:** Tuist 3.42.2, set only in `.tool-versions`. There are no CI files, scripts or other pins.
- **Target:** Tuist 4.206.0, which is already installed and is the active CLI.
- **Tools:** Xcode 27.3, Swift 6.4.4.

## What I checked
- **Before migrating (Tuist 3.42.2):** `tuist generate` worked, the `App` scheme built, and its 1 test passed on an iPhone 17 Pro simulator. The app is built for iPhone only.
- **Breaking changes:** I couldn't read Tuist's release notes because web access was denied. Instead I checked the 4.206.0 `ProjectDescription` interface installed on this machine and ran the current manifests under 4.206.0:
  - **`Project.swift` must change.** Generating fails with "extra arguments at positions #1…#7" and "missing argument for parameter 'from'" at each `Target(` call. In 4.x, `Target` can only be built with `.target(name:destinations:…deploymentTargets:…)`.
  - **`Tuist/Config.swift` does not have to change.** In a scratch copy with only `Project.swift` fixed, 4.206.0 generated the project. It printed one warning: "Tuist/Config.swift is deprecated. Rename Tuist/Config.swift to Tuist.swift at the root."

## Proposed changes
1. **`.tool-versions`:** `tuist 3.42.2` → `tuist 4.206.0`.
2. **`Project.swift`** (required), for both targets:
   - `Target(` becomes `.target(`.
   - `platform: .iOS` becomes `destinations: [.iPhone]`. I'm using `[.iPhone]` rather than `.iOS` because `.iOS` would also add iPad, Mac and Vision Pro. `[.iPhone]` keeps the app iPhone-only, as it is now.
   - `deploymentTarget: .iOS(targetVersion: "17.0", devices: [.iphone])` becomes `deploymentTargets: .iOS("17.0")`.
   - Nothing else in the file changes.
3. **`Tuist/Config.swift`:** left alone, since nothing forces a change. The deprecation warning will then show on every Tuist run.
   - **Option 3b:** rename it to `Tuist.swift` at the project root with the same content, which removes the warning.

After that I'll run generate, build and the tests under 4.206.0 and compare them with the results from 3.42.2. I tried this `Project.swift` change in a scratch copy and the project generated.

**Should I go ahead with 1–2, and do you want option 3b as well?**

```ios-tuist-result
skill: ios-tuist-migrate
outcome: blocked
version_evidence:
  effective: 3.42.2
  source: .tool-versions
  conflicts: []
  collected_by: script
files_changed: []
dependency_edges_added: []
dependency_edges_removed: []
validation: {generate: not-run, build: not-run, test: not-run}
unverified:
  - Tuist release notes not read (web access denied); breaking changes checked against the installed 4.206.0 ProjectDescription interface and real generate errors instead
```
