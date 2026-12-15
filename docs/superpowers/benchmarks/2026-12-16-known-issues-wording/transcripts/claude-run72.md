I converted `CleanFeature` to buildable folders. The project generates, builds, and all tests pass. The change is one line in `Project.swift`; no files were moved or edited, and nothing is committed.

**Version:** Tuist 4.206.0 is pinned in `.tool-versions` and is also the installed version. Buildable folders need 4.62.0 or later, so that's fine.

**Safety checks for CleanFeature:**
- **Exclude patterns:** none. It used plain globs (`CleanFeature/Sources/**`, `CleanFeature/Resources/**`) with no per-file settings.
- **Other targets pointing at its files:** none. `CleanFeatureTests` depends on the target as a whole.
- **Static framework with resources:** this one applies, so it's not fully clear. Tuist has broken resource handling for this setup before: an original bug (tuist/tuist#8547), then two regressions (#9156, #9289). I did check the result directly: `dummy.txt` ends up in `App.app/RestyleCandidate_CleanFeature.bundle/`, so the bundle copy works here.
- **Folder overlap with other targets:** none.
- **Generated files or symlinks:** none. Everything under `CleanFeature/` is a normal committed file.

**Change:**
```diff
-            sources: ["CleanFeature/Sources/**"],
-            resources: ["CleanFeature/Resources/**"]
+            buildableFolders: ["CleanFeature/Sources", "CleanFeature/Resources"]
```

**Checks run:**
- `tuist generate` worked before and after the change.
- Comparing the generated Xcode project before and after, the only changes are CleanFeature's Sources and Resources folders, which are now synced folders. App, AppTests, ExcludeFeature and their tests are unchanged.
- `xcodebuild test` on an iPhone 17 Pro simulator (iOS 26.0) succeeded. The suites for AppTests, CleanFeatureTests and ExcludeFeatureTests all passed.
- I deleted the generated `Derived/`, `.xcodeproj` and `.xcworkspace` afterwards.

**Not checked:** I didn't read Tuist's release notes for a static-framework resources regression in 4.206.0. The passing build and the bundle check cover this project only.

**Watch for:** if you upgrade Tuist later, check that `dummy.txt` still ends up inside `App.app`. Any file added under `CleanFeature/Sources` or `CleanFeature/Resources` now joins the target automatically.

```ios-tuist-result
skill: ios-tuist-restyle
outcome: completed
version_evidence:
  effective: 4.206.0
  source: .tool-versions
  conflicts: []
  collected_by: script
files_changed: [Project.swift]
dependency_edges_added: []
dependency_edges_removed: []
validation: {generate: pass, build: pass, test: pass}
unverified: ["CleanFeature static-framework resources: Tuist release notes for 4.206.0 not checked; residual regression risk (tuist/tuist#9156, #9289)"]
```
