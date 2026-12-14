I converted CleanFeature to buildable folders. I left ExcludeFeature as it was, because converting it would silently start compiling the files it currently excludes. The only file changed is `Project.swift`, and nothing is committed.

**Version Context:** The project pins Tuist 4.206.0 in `.tool-versions`, and the active CLI matches. Buildable folders need Tuist 4.62.0 or later, so the version is fine. Toolchain is Xcode 27.2 and Swift 6.4.2.

**Targets Requested:** CleanFeature, ExcludeFeature

**Checklist Results**
- **CleanFeature:**
  - It has no exclude patterns or per-file settings.
  - No other target points at individual files inside `CleanFeature/`.
  - Its folders don't overlap with any other target's paths.
  - Nothing under it is generated or symlinked.
  - It is a static framework with resources, which is the risky case. Tuist has broken resource copying for these at least twice before. My notes recorded one of those bugs (tuist/tuist#9289) as still present at 4.206.0. I tested this in a scratch copy, and in the real tree afterwards: `dummy.txt` was copied into `App.app/RestyleCandidate_CleanFeature.bundle/` both times. The bug didn't reproduce, so the conversion is safe, with some risk remaining (see Risks).
- **ExcludeFeature:** Its sources use `.glob("ExcludeFeature/Sources/**", excluding: ["ExcludeFeature/Sources/Preview/**"])`. Buildable folders have no way to exclude a sub-path, so this target can't be converted safely.

**Targets Converted**
- **CleanFeature** (`Project.swift`):
  ```diff
  -            sources: ["CleanFeature/Sources/**"],
  -            resources: ["CleanFeature/Resources/**"]
  +            buildableFolders: ["CleanFeature/Sources", "CleanFeature/Resources"]
  ```
  No files were moved or edited on disk.

**Targets Refused**
- **ExcludeFeature:** Converting it would start compiling `ExcludeFeature/Sources/Preview/PreviewOnly.swift`, which is currently excluded. I made no changes to it.

**Validation Performed**
- `tuist generate` succeeded.
- The CleanFeature scheme built for the iOS Simulator.
- CleanFeatureTests and AppTests passed on an iOS 17+ simulator. AppTests was included because App depends on CleanFeature.
- `dummy.txt` is inside the built `App.app`.
- I diffed the generated project before and after. The only changes involve CleanFeature's sources and resources. Nothing for ExcludeFeature, its tests, App or AppTests changed.
- I deleted the generated `.xcodeproj`, `.xcworkspace` and `Derived/` afterwards.

**Unverified Items**
- ExcludeFeature not converted: it excludes `Sources/Preview/**`.
- I only built for the Simulator in Debug. A device or Release/archive build wasn't run.

**Risks / Follow-up**
- Resource copying for static frameworks has regressed in Tuist before, so it could break again. Recheck that resources end up in the app after any Tuist upgrade.
- The note marking #9289 as present at 4.206.0 (last checked 2026-10-13) doesn't match what I saw here. Someone should recheck it and update the note.
- ExcludeFeature could be converted later if `Preview/` moves out of `Sources/`. That's a file-layout change for you to decide on, so I didn't do it.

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
