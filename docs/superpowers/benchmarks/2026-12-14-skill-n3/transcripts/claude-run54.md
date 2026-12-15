I converted CleanFeature to `buildableFolders` and left ExcludeFeature unchanged, because converting it would silently compile its Preview files into the build. The project generates, builds and passes its tests after the change. The only file changed is `Project.swift`, and nothing is committed.

**Version:** Tuist 4.206.0, pinned in `.tool-versions` and matching the installed CLI. That is above the 4.62.0 minimum for `buildableFolders`. Xcode 27.2, Swift 6.4.2.

## CleanFeature — converted
I checked each risk that could make the conversion unsafe:
- **Exclusions:** it has no exclude patterns and no per-file compiler flags.
- **Other targets' file references:** no other target points at an individual file inside `CleanFeature/`. They only depend on it as a whole target.
- **Overlapping folders:** no other target claims `CleanFeature/Sources` or `CleanFeature/Resources`.
- **Generated files:** none. Everything in those folders is a plain committed file.
- **Static framework with resources:** this is the one real risk. It's a `.staticFramework` that declares `resources:`, and Tuist has a history of losing resources in that setup. The skill's known-issues list says one of these bugs (tuist/tuist#9289) was still present at 4.206.0 as of 2026-10-13. I tested it on a scratch copy and it did not happen here: `dummy.txt` ends up in `App.app/RestyleCandidate_CleanFeature.bundle/` both before and after the conversion. I went ahead, but I'm still counting this as a residual risk rather than settled.

The change in `Project.swift`:
```diff
-            sources: ["CleanFeature/Sources/**"],
-            resources: ["CleanFeature/Resources/**"]
+            buildableFolders: ["CleanFeature/Sources", "CleanFeature/Resources"]
```

## ExcludeFeature — not converted
Its sources use an exclusion: `.glob("ExcludeFeature/Sources/**", excluding: ["ExcludeFeature/Sources/Preview/**"])`. `buildableFolders` has no way to exclude a path, so converting would pull `Sources/Preview/PreviewOnly.swift` into the framework without any warning. I made no changes to it.

## Checks run
- **Generate:** `tuist generate` succeeds.
- **Build:** the App build succeeds, and `dummy.txt` is inside the app's CleanFeature resource bundle.
- **Tests:** the App, CleanFeature and workspace schemes all pass (AppTests, CleanFeatureTests and ExcludeFeatureTests).
- **Untouched targets:** I compared the generated project before and after the change. The entries for App, AppTests, ExcludeFeature and ExcludeFeatureTests are identical, and the App and ExcludeFeature schemes are byte-identical. I didn't diff the whole project file, because regenerating it with no changes doesn't give identical output.

## Not verified
- I checked that the resource is in the built app, not that the app loads it at runtime. Another known bug (tuist/tuist#9156) crashes at runtime with `BundleNotFound`, and it isn't ruled out.
- The known-issues entry for #9289 says the bug is present at 4.206.0, but my test didn't reproduce it. That entry is probably out of date and worth rechecking.

## Follow-up
- Recheck CleanFeature's resource bundle whenever you change the pinned Tuist version.
- ExcludeFeature can be converted later if the Preview files move out of `Sources/`, or if Tuist adds a way to exclude paths from `buildableFolders`.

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
unverified:
  - "CleanFeature runtime Bundle.module lookup (tuist/tuist#9156) not exercised"
  - "known-issues #9289 'present at 4.206.0' entry not reproduced locally; entry may be stale"
```
