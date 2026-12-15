I converted CleanFeature to buildable folders. It generates, the App builds, and its test passes. One risk is still open: the target is a static framework with resources, and that setup has broken in Tuist before (details below).

**Version:** the project is pinned to Tuist 4.206.0 in `.tool-versions`, and the installed CLI matches. That is above 4.62.0, the first version with `buildableFolders`.

**Safety checks for CleanFeature:**
- **Exclusions:** none. Its sources and resources were plain `**` globs, with no `excluding:` or per-file flags.
- **Other targets pointing at its files:** none. No other target references a file inside `CleanFeature/Sources` or `CleanFeature/Resources`.
- **Static framework with resources:** this applies, so it's checked but not fully clear. Tuist fixed an original bug here (tuist/tuist#8547, ~4.100.0), then it broke again in 4.128.2 (#9156) and 4.133.1 (#9289), and there's no recorded fix for either. I didn't treat the version alone as proof of safety. Instead I built the App before and after and compared where the resource file ends up (below).
- **Overlapping folders:** none. `CleanFeatureTests` uses `CleanFeature/Tests/**`, a sibling folder rather than a parent, so nothing is claimed twice.
- **Generated sources or symlinks:** none. The folders hold only committed files.

**Change** (only `Project.swift`; no files moved or edited):
```diff
-            sources: ["CleanFeature/Sources/**"],
-            resources: ["CleanFeature/Resources/**"]
+            buildableFolders: ["CleanFeature/Sources", "CleanFeature/Resources"]
```

**Validation:**
- `tuist generate` succeeded.
- The App scheme built for the iOS Simulator, both before and after the change.
- `dummy.txt` ends up at `App.app/RestyleCandidate_CleanFeature.bundle/dummy.txt` before and after, so the missing-resource bug didn't show up here.
- The CleanFeature tests ran on an iOS 27 simulator: 1 test, 0 failures. My first attempt picked an iOS 15.4 simulator, below the 17.0 deployment target, so I reran it.
- In the generated project, the only changed entries are CleanFeature's source and resource files, now in synchronized folders. App, AppTests, ExcludeFeature, ExcludeFeatureTests and CleanFeatureTests are unchanged.

**Not checked:**
- Whether the 4.128.2 bug (#9156, a crash because the resource bundle can't be found at runtime) affects this target. I only checked the built app's files and didn't run the app.

**Follow-up:**
- Because of that open risk, it's worth launching the app once and confirming CleanFeature can load `dummy.txt` at runtime.
- The change isn't committed.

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
unverified: ["CleanFeature static-framework resources: runtime bundle lookup (tuist/tuist#9156) not exercised; build-output placement verified only"]
```
