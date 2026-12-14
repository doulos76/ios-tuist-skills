I converted CleanFeature to buildable folders. The project generates and the App builds with CleanFeature's resource still bundled. CleanFeature's one test passes. The only change is two lines in `Project.swift`, and no source or resource files were touched.

**Version:** the project pins Tuist 4.206.0 in `.tool-versions`. That is above 4.62.0, the first version with buildable folders. No other version pins conflict. Local tools: Xcode 27.2, Swift 6.4.2.

**Targets requested:** CleanFeature only.

**Safety checks for CleanFeature:**
- **Exclusions:** none. The target used plain path patterns with no excluded paths and no per-file compiler flags.
- **Files used by other targets:** none. No other target lists a file inside `CleanFeature/Sources` or `CleanFeature/Resources`.
- **Static framework with resources:** this one applies, because CleanFeature is a `.staticFramework` with a resource (`dummy.txt`). Tuist has had several bugs here. The most recent one (tuist/tuist#9289) left the resource out of the built app, and its fixed version is unknown. I tested it in a scratch copy, building the App before and after the change. In both builds `dummy.txt` ended up in `App.app/RestyleCandidate_CleanFeature.bundle/`. The skill's own recorded check for 4.206.0 (2026-10-13) found the same thing. So it passes on the pinned version, but some risk remains (see below).
- **Overlap with other targets:** none. `CleanFeature/Tests` belongs only to CleanFeatureTests and is not included in the new folders.
- **Generated sources:** none. Both folders contain only ordinary committed files.

**Change in `Project.swift`:**
```diff
-            sources: ["CleanFeature/Sources/**"],
-            resources: ["CleanFeature/Resources/**"]
+            buildableFolders: ["CleanFeature/Sources", "CleanFeature/Resources"]
```

**Not converted:** nothing that was requested. You only named CleanFeature, so ExcludeFeature was left alone. It couldn't be converted safely anyway, because it relies on excluding `Sources/Preview/**` and buildable folders have no way to express that.

**Checks run:**
- `tuist generate` succeeded.
- The App scheme built for the simulator, and `dummy.txt` is inside the built app.
- CleanFeature's tests ran on an iOS 17+ simulator: 1 test, 0 failures.
- I compared the generated Xcode project before and after the change. The only difference is that CleanFeature's two files are now picked up from their folders instead of listed one by one. Nothing changed for App, AppTests, CleanFeatureTests, ExcludeFeature or ExcludeFeatureTests.
- I deleted the generated workspace and project files afterwards, so `git status` shows only `Project.swift` changed.

**Not checked:**
- I didn't run the other targets' test suites (AppTests, ExcludeFeatureTests), since their generated setup was unchanged.
- I didn't check at runtime that the app can load the resource. The check was that the file is in the built app, and no CleanFeature code reads the resource yet.

**Remaining risk:**
- **Resource bug on a Tuist upgrade:** the resource-copying bug in Tuist has come back before and has no confirmed fix. If you later upgrade Tuist, check that `dummy.txt` (or any future CleanFeature resource) still ends up in `App.app`.
- **New files are picked up automatically:** any file added under `CleanFeature/Sources` or `CleanFeature/Resources` is now included without editing the manifest.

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
unverified: []
```
