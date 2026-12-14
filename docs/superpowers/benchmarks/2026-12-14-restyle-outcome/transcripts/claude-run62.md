I converted CleanFeature to buildable folders. I refused ExcludeFeature: converting it would silently start compiling `Sources/Preview/`, which it currently excludes.

**Version:** the project pins Tuist 4.206.0 in `.tool-versions`, and that is also the installed version. Buildable folders need 4.62.0 or later, so the version is fine. The manifests use the current `.target(...)` syntax.

**Targets requested:** CleanFeature, ExcludeFeature

### Checklist results
**CleanFeature:**
- **Exclude patterns:** none. It uses plain globs with no per-file compiler flags.
- **Other targets pointing at its files:** none. No other target names an individual file inside `CleanFeature/Sources` or `CleanFeature/Resources`.
- **Static framework with resources:** this is the risky item. CleanFeature is a `.staticFramework` that declares `resources:`, and there's a known Tuist bug (#9289) where the resource bundle isn't copied into the app. I tested the conversion in a scratch copy at 4.206.0, and `dummy.txt` still ended up in `App.app/RestyleCandidate_CleanFeature.bundle/` both before and after. So the bug doesn't show up for this target, but some risk remains (see below).
- **Overlap with other targets:** none. CleanFeatureTests uses the sibling folder `CleanFeature/Tests`, which doesn't overlap.
- **Generated or derived sources:** none. All files are committed and there are no symlinks.

**ExcludeFeature:** its sources use `.glob("ExcludeFeature/Sources/**", excluding: ["ExcludeFeature/Sources/Preview/**"])`. Buildable folders can't exclude a path inside an included folder, so I refused it.

### Targets converted
- **CleanFeature**, in `Project.swift`:
  ```diff
  -            sources: ["CleanFeature/Sources/**"],
  -            resources: ["CleanFeature/Resources/**"]
  +            buildableFolders: ["CleanFeature/Sources", "CleanFeature/Resources"]
  ```
  No source or resource files were moved or edited.

### Targets refused
- **ExcludeFeature:** converting it would quietly start compiling `ExcludeFeature/Sources/Preview/PreviewOnly.swift`. I made no changes to it.

### Validation
- `tuist generate` succeeded.
- The App, CleanFeature and ExcludeFeature schemes built and their tests passed on an iOS 17+ simulator (1 test each). My first run picked an iOS 15/16 simulator and failed on the deployment target, so I reran it.
- In the real build, `dummy.txt` is inside `App.app/RestyleCandidate_CleanFeature.bundle/`.
- I compared the generated project against one generated from the original manifest. The only change is that `CleanFeature.swift` and `dummy.txt` no longer appear in explicit build phases, which is expected because they now come from the synced folders. No other target's file membership changed.
- I deleted the generated `Derived/`, `.xcodeproj` and `.xcworkspace` afterwards, so the only change in the working tree is `Project.swift`. Nothing is committed.

### Unverified items
- ExcludeFeature not converted: it uses an exclude pattern (`Sources/Preview/**`).
- I only checked the Debug simulator build for the resource bundle, not Release or archive builds.

### Risks / follow-up
- **CleanFeature resources:** Tuist's handling of resources in static frameworks has broken before (#8547, then #9156 and #9289), and #9289 has no recorded fix version. If you upgrade Tuist, check again that `dummy.txt` is still inside `App.app`.
- **ExcludeFeature:** it can only be converted once `Preview/` moves out of `Sources/`, or once Tuist adds a way to exclude paths from buildable folders.

```ios-tuist-result
skill: ios-tuist-restyle
outcome: partial
version_evidence:
  effective: 4.206.0
  source: .tool-versions
  conflicts: []
  collected_by: script
files_changed: [Project.swift]
dependency_edges_added: []
dependency_edges_removed: []
validation: {generate: pass, build: pass, test: pass}
unverified: ["ExcludeFeature not converted: exclude pattern ExcludeFeature/Sources/Preview/**"]
```
