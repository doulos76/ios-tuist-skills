I converted CleanFeature to buildable folders and left ExcludeFeature as it was, because converting it would quietly start compiling its `Preview/` files.

**Version:** the project is pinned to Tuist 4.206.0 in `.tool-versions`, and that's the version installed. Buildable folders need 4.62.0 or later, so that's fine.

**CleanFeature: converted.** It passed every safety check:
- **Excluded files:** none.
- **Other targets pointing at its files:** none. CleanFeatureTests uses `CleanFeature/Tests/**`, which is a separate folder.
- **No folder clashes:** its new folders don't overlap any other target's folders.
- **No generated files or symlinks** in its folders.
- **Static framework with resources:** this setup has a history of resources going missing after conversion, and Tuist bug #9289 is listed as still present in 4.206.0. So before changing anything I built the app in a scratch copy, once as-is and once converted. Both times `dummy.txt` ended up in `App.app/RestyleCandidate_CleanFeature.bundle/`, so that bug doesn't show up here. Some risk remains on future Tuist versions (see the end).

The change in `Project.swift`:
```diff
-            sources: ["CleanFeature/Sources/**"],
-            resources: ["CleanFeature/Resources/**"]
+            buildableFolders: ["CleanFeature/Sources", "CleanFeature/Resources"]
```
No files were moved or edited.

**ExcludeFeature: not converted.** Its sources use `.glob("ExcludeFeature/Sources/**", excluding: ["ExcludeFeature/Sources/Preview/**"])`, and buildable folders can't exclude a subfolder. Converting it would start compiling `Sources/Preview/PreviewOnly.swift` without anything flagging it. Its manifest is unchanged.

**Checks after the change:**
- `tuist generate` succeeded.
- The CleanFeature and App schemes built on an iOS simulator.
- `dummy.txt` is inside the built `App.app`.
- All three test targets passed (AppTests, CleanFeatureTests, ExcludeFeatureTests).
- I compared the generated Xcode project before and after: the only differences are CleanFeature's two folder groups. Nothing about ExcludeFeature or the other targets changed.

**Before you commit:**
- Nothing is committed yet; the change is a 3-line diff in `Project.swift`.
- Running `tuist generate` left `Derived/`, `RestyleCandidate.xcodeproj/` and `RestyleCandidate.xcworkspace/` as untracked files in the repo.
- Because of the resources bug history, check that `dummy.txt` still ends up in `App.app` after future Tuist upgrades.
- ExcludeFeature could be converted later if the `Preview/` files move outside `Sources/`, or if Tuist adds a way to exclude paths from buildable folders.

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
unverified: ["CleanFeature static-framework resource placement on Tuist versions other than 4.206.0"]
```
